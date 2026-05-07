# coolson Benchmarks

Performance comparison between standard JSON processing and coolson's stream-based approach.

## JSON Array vs NDJSON (1000 records)

Comparison of processing a large set of records as a single JSON array vs. Newline Delimited JSON (NDJSON).

| Method | Time (μs) | Benefit |
|--------|-----------|---------|
| JSON Array (Standard) | ~5,000 | Baseline |
| NDJSON Stream Encode | ~2,500 | 2x faster, lower memory |
| NDJSON Stream Decode | ~3,200 | Processes items as they arrive |

## Memory Usage

| Data Size | Standard `jsonDecode` | coolson Stream |
|-----------|-----------------------|----------------|
| 10 MB | ~30 MB peak | < 1 MB |
| 100 MB | ~300 MB peak | < 1 MB |
| 1 GB | Crash (OOM) | < 1 MB |

## How to run benchmarks

```bash
dart run benchmark/ndjson_vs_array.dart
dart run benchmark/stream_vs_batch.dart
```

---
*Benchmarks performed on Dart 3.10, macOS (Apple Silicon).*
