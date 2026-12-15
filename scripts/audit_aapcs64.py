#!/usr/bin/env python3
"""
Static AAPCS64 ABI & ARMv8-A Immediate Auditor for asm/arm64/ios_notes_arm64.s.
Verifies:
  1. Every %function using callee-saved GPRs x19..x28 (or w19..w28) saves and
     restores them symmetrically on the stack.
  2. Every %function using callee-saved FP registers d8..d15 (or s8..s15) saves
     and restores them symmetrically on the stack.
  3. Every 12-bit add/sub/cmp immediate constant is within valid encoding range.
"""
import re
import sys
from pathlib import Path


def audit_assembly(asm_path: Path) -> int:
    text = asm_path.read_text(encoding="utf-8")
    raw_lines = text.splitlines()

    equ_vals = {}
    for line in raw_lines:
        m = re.match(r"^\s*\.equ\s+([A-Za-z0-9_]+)\s*,\s*(-?0x[0-9A-Fa-f]+|-?\d+)", line)
        if m:
            equ_vals[m.group(1)] = int(m.group(2), 0)

    imm_errors = 0
    for idx, line in enumerate(raw_lines, 1):
        code = line.split("//")[0]
        m = re.match(r"^\s*(add|adds|sub|subs|cmp)\s+[^#]+#([A-Za-z0-9_]+)\s*$", code)
        if m:
            op, sym = m.group(1), m.group(2)
            val = equ_vals.get(sym)
            if val is None:
                try:
                    val = int(sym, 0)
                except ValueError:
                    continue
            valid = (0 <= val <= 4095) or (val > 0 and (val & 0xFFF) == 0 and (val >> 12) <= 4095)
            if not valid:
                print(f"[IMM-ERROR] Line {idx}: {op} immediate out of 12-bit range ({sym}={hex(val)})")
                imm_errors += 1

    # Strip .macro ... .endm definitions before scanning functions
    clean_lines = []
    in_macro = False
    for line in raw_lines:
        s = line.split("//")[0].strip()
        if s.startswith(".macro"):
            in_macro = True
            continue
        if s.startswith(".endm"):
            in_macro = False
            continue
        if not in_macro:
            clean_lines.append(s)

    funcs = []
    cur_name, cur_body = None, []
    for s in clean_lines:
        m = re.match(r"\.type\s+([A-Za-z_][A-Za-z0-9_]*)\s*,\s*%function", s)
        if m:
            if cur_name:
                funcs.append((cur_name, cur_body))
            cur_name, cur_body = m.group(1), []
        elif s.startswith(".section"):
            if cur_name:
                funcs.append((cur_name, cur_body))
                cur_name = None
        elif cur_name:
            cur_body.append(s)
    if cur_name:
        funcs.append((cur_name, cur_body))

    abi_errors = 0
    for fname, body in funcs:
        btxt = "\n".join(body)
        used = {r for r in range(19, 29) if re.search(rf"\b[xw]{r}\b", btxt)}
        saved, restored = set(), set()
        for s in body:
            for m in re.finditer(r"\bstp\s+x(\d+)\s*,\s*x(\d+)\s*,\s*\[sp", s):
                saved.update([int(m.group(1)), int(m.group(2))])
            for m in re.finditer(r"\bstr\s+x(\d+)\s*,\s*\[sp", s):
                saved.add(int(m.group(1)))
            for m in re.finditer(r"\bldp\s+x(\d+)\s*,\s*x(\d+)\s*,\s*\[sp", s):
                restored.update([int(m.group(1)), int(m.group(2))])
            for m in re.finditer(r"\bldr\s+x(\d+)\s*,\s*\[sp", s):
                restored.add(int(m.group(1)))
        if used - saved or used - restored:
            print(
                f"[AAPCS64-GPR-ERROR] {fname}: used={sorted(used)} "
                f"unsaved={sorted(used - saved)} unrestored={sorted(used - restored)}"
            )
            abi_errors += 1

        fp_used = {r for r in range(8, 16) if re.search(rf"\b[ds]{r}\b", btxt)}
        if fp_used:
            print(f"[AAPCS64-FPR-ERROR] {fname}: uses callee-saved FP regs {sorted(fp_used)}")
            abi_errors += 1

    print(
        f"[AAPCS64-AUDIT] {asm_path}: {len(raw_lines)} lines, {len(funcs)} functions audited -> "
        f"{abi_errors} ABI errors, {imm_errors} immediate errors."
    )
    return 1 if (abi_errors or imm_errors) else 0


if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("asm/arm64/ios_notes_arm64.s")
    sys.exit(audit_assembly(target))
