#!/usr/bin/env python3
"""vLLM offline-generation benchmark harness.

One invocation loads the pinned model once and measures fixed greedy generation
workloads.  The harness writes a JSON record per scenario with the generated
token count, elapsed seconds and derived tokens/s so the strict parser can
verify every sample.  Temperature is 0 and the sampling seed is fixed, so the
token counts are deterministic.
"""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

PROMPT = "The quick brown fox jumps over the lazy dog. The rabbitmq case studies show that"
BATCH_PROMPTS = [
    "The quick brown fox jumps over the lazy dog. The rabbitmq case studies show that",
    "Amdahl's law states that the speedup of a parallel system is limited by",
    "The vector database stores embeddings together with their metadata so that",
    "In high-throughput inference the scheduler must balance preemption and",
    "The columnar file format batches small writes and compresses dictionaries",
    "Kernel optimizations for attention mainly target the memory bandwidth of",
    "Distributed training pipelines shard both parameters and optimizer state to",
    "The measurement harness fixed the random seed so that generated tokens are",
]
MAX_TOKENS = 64


def atomic_write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(f".{path.name}.tmp")
    temporary.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temporary.replace(path)


def run_generation(llm, prompts: list[str], expected_tokens: int) -> dict:
    from vllm import SamplingParams

    params = SamplingParams(temperature=0.0, max_tokens=MAX_TOKENS, seed=42)
    started = time.monotonic()
    outputs = llm.generate(prompts, params)
    elapsed = time.monotonic() - started
    tokens = 0
    texts = []
    for output in outputs:
        generated = output.outputs[0]
        tokens += len(generated.token_ids)
        texts.append(generated.text[:80])
    if tokens < expected_tokens:
        raise RuntimeError(
            f"generated {tokens} tokens, expected at least {expected_tokens}"
        )
    return {
        "prompts": len(prompts),
        "max_tokens_per_prompt": MAX_TOKENS,
        "tokens_generated": tokens,
        "elapsed_seconds": round(elapsed, 6),
        "tokens_per_second": round(tokens / elapsed, 6),
        "sample_text": texts[0],
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--scenario", required=True, choices=["gen_64_batch1", "gen_64_batch8"])
    parser.add_argument("--json", required=True, type=Path)
    parser.add_argument("--model", required=True)
    parser.add_argument("--revision", required=True)
    args = parser.parse_args()

    from vllm import LLM, __version__

    prompts = [PROMPT] if args.scenario == "gen_64_batch1" else BATCH_PROMPTS
    expected_tokens = len(prompts) * MAX_TOKENS

    llm = LLM(
        model=args.model,
        revision=args.revision,
        max_model_len=512,
        dtype="float32",
        enforce_eager=True,
        seed=42,
    )
    # Warmup: one short generation so engine init, graph setup and allocator
    # behavior are excluded from every measured repetition.
    run_generation(llm, [PROMPT], 1)
    record = run_generation(llm, prompts, expected_tokens)
    payload = {
        "scenario": args.scenario,
        "model": args.model,
        "revision": args.revision,
        "vllm_version": __version__,
        **record,
    }
    atomic_write_json(args.json, payload)
    print(
        f"[vllm-bench] {args.scenario}: tokens={payload['tokens_generated']} "
        f"elapsed={payload['elapsed_seconds']:.2f}s rate={payload['tokens_per_second']:.1f}tok/s",
        flush=True,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
