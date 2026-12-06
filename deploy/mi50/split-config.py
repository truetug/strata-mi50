#!/usr/bin/env python3
"""The split engine's run config from the Qwen config that setup wrote: split-config.py CONFIG_DIR OUT [LANES] [CARDS].

The model, API key, tokenizer and picture reader stay. The engine and its switches change; docs/SPLIT_ENGINE.md says
why each is set. CARDS (default: the STRATA_SPLIT_CARDS the image carries, else 4) picks the compiled engine, so the
four-card defaults stay: 4 lanes and a 131072-token context. Two cards default to one lane and 8192 tokens (LAB-011);
LANES overrides the lane count without changing the card count. A --mtp DIR whose folder holds draft_vocab.bin needs
no --mtp-draft-vocab; the draft vocabulary is then DIR/draft_vocab.bin, the same default the engine uses."""
import glob
import json
import os
import sys


def main(config_dir: str, out: str, lanes: int = 0, cards: int = 4) -> None:
    found = sorted(glob.glob(os.path.join(config_dir, "strata-*.json")))
    if not found:
        sys.exit(f"no strata-*.json in {config_dir}: run deploy/mi50/run.sh once first")
    cfg = json.load(open(found[0], encoding="utf-8"))
    args = cfg["args"]

    def flag(name: str) -> str:
        if name not in args:
            sys.exit(f"{found[0]} has no {name}")
        return args[args.index(name) + 1]

    if not lanes:
        lanes = 4 if cards == 4 else 1
    max_context = 131072 if cards == 4 else 8192
    draft_vocab = flag("--mtp-draft-vocab") if "--mtp-draft-vocab" in args else os.path.join(flag("--mtp"), "draft_vocab.bin")
    cfg["exe"] = f"/opt/strata/engine/strata-split-{cards}"
    cfg["args"] = ["--native", flag("--native"), "--mtp", flag("--mtp"), "--draft-vocab", draft_vocab,
                   "--max-context", str(max_context), "--spec", "2", "--lookup", "15", "--conversation-cache-mib", "4096",
                   "--batch", str(lanes)]
    if cfg.get("vision"):
        cfg["args"].append("--vision")
    cfg["env"] = {"FNX_ARENA": "0", "FNX_EXPERT_RAM_GIB": "off", "FNX_PF_RCCL": "0", "FNX_RING_GRID": "32", "FNX_PRECAP": "0"}
    cfg["parallel"] = lanes
    cfg["drafting"] = "mtp"
    cfg["split_engine_note"] = f"all-cards split on {cards}x MI50"
    log_name = "strata-split.log" if cards == 4 else f"strata-split-{cards}.log"
    cfg["log"] = os.path.join(os.path.dirname(cfg.get("log") or "/data/logs/x"), log_name)
    cfg.pop("layer_split", None)
    with open(out, "w", encoding="utf-8") as f:
        json.dump(cfg, f, indent=1)
    print("wrote", out)


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    lanes = int(sys.argv[3]) if len(sys.argv) > 3 and sys.argv[3] else 0
    cards = int(sys.argv[4]) if len(sys.argv) > 4 and sys.argv[4] else int(os.environ.get("STRATA_SPLIT_CARDS", "4"))
    main(sys.argv[1], sys.argv[2], lanes, cards)
