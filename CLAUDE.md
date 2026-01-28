# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Entity substitution testing pipeline using masked language models (primarily ModernBERT) on the DWIE (Deutsche Welle Information Extraction) dataset. The project evaluates relation extraction by masking entity mentions and measuring model predictions using pseudo-log-likelihood scoring.

## Important Constraints

**DO NOT modify files in `modernbert-dwie/`** - This is a colleague's code (Riley Capshaw). Run it as-is per their instructions. Create wrapper scripts, SLURM jobs, or other tooling outside that directory.

## Commands

### Running Experiments

From within `modernbert-dwie/` directory:
```bash
# DWIE dataset
python EntitySubstituteTest.py 2 3 dwie all res/dwie modernbert 0

# DWIE-shred variant
python EntitySubstituteTest.py 2 3 dwieshred-4421 all res/dwieshred modernbert 0
```

**Arguments:** `<max_num_blanks> <max_num_passes+1> <dataset> <split> <output_folder> <model> <start_doc>`

- Both commands can run in parallel without interference
- Resumption: Change `start_doc` (last arg) to the last completed document number
- Pipeline skips already-completed work but processes documents sequentially to detect this

### Available Models

`bert`, `roberta`, `distilbert`, `biobert`, `pubmedbert`, `medbert`, `modernbert`, `modernbert-large`, `modernbert-base`

### Dependencies

```bash
pip install -r modernbert-dwie/requirements.txt
```

Requires Python 3.11, torch>=2.5.1, transformers>=4.48, flash-attn==2.7.4.post1

## Berzelius HPC Deployment

### Deployment Steps

1. Upload this repo to Berzelius:
   ```bash
   rsync -avz --exclude '.git' ./ x_anbue@berzelius.nsc.liu.se:/home/x_anbue/RileyLM/
   ```

2. SSH to Berzelius and set HF_TOKEN in your environment (e.g., `~/.bashrc`)

3. Submit jobs:
   ```bash
   # Option A: Run both experiments sequentially (single job)
   sbatch /home/x_anbue/RileyLM/scripts/run_modernbert_dwie.sh

   # Option B: Run both in parallel (two jobs, faster)
   sbatch /home/x_anbue/RileyLM/scripts/run_dwie.sh
   sbatch /home/x_anbue/RileyLM/scripts/run_dwieshred.sh
   ```

4. Monitor:
   ```bash
   squeue -u $USER
   tail -f /home/x_anbue/RileyLM/logs/*.out
   ```

### SLURM Scripts

| Script | Purpose |
|--------|---------|
| `scripts/run_modernbert_dwie.sh` | Both experiments sequentially |
| `scripts/run_dwie.sh` | DWIE only (parallel option) |
| `scripts/run_dwieshred.sh` | DWIE-shred only (parallel option) |

### Output Locations

Results are pickle files written to (relative to `modernbert-dwie/`):
- `res/dwie/` - DWIE experiment results
- `res/dwieshred/` - DWIE-shred experiment results

### Cluster Specs
- SLURM job scheduler
- 40GB A100 GPUs (1 GPU sufficient, ~20GB VRAM used)
- 48 hour job timeout configured
- Apptainer/Singularity containers available if needed

### File Paths (user: x_anbue)

| Purpose | Path |
|---------|------|
| This repo on HPC | `/home/x_anbue/RileyLM/` |
| Large storage (models, checkpoints, data) | `/proj/berzelius-aiics-real/users/x_anbue/` |
| HuggingFace cache | `/proj/berzelius-aiics-real/users/x_anbue/.huggingface_cache` |
| Job logs | `/home/x_anbue/RileyLM/logs/` |

### Required Environment Variables

Set `HF_TOKEN` before submitting jobs (scripts handle the rest):
```bash
export HF_TOKEN="your_huggingface_token"
```

### Resuming After Interruption

If a job fails or times out, modify the `start_doc` parameter in the script (last argument, currently `0`) to the last completed document number. The pipeline processes documents sequentially and can resume.

## Architecture

### Core Class: FitBert

[EntitySubstituteTest.py](modernbert-dwie/EntitySubstituteTest.py) - Single-file pipeline (~1900 lines)

`FitBert` wraps HuggingFace masked language models with methods for:
- Token masking and embedding manipulation
- Pseudo-log-likelihood scoring for relation extraction
- Batch processing with memory management for large documents

### Key Functions

- `extend_bert()` - Extends FitBert with blank token support for entity masking
- `process_documents()` - Main entry point iterating over dataset documents
- `run_many_experiments()` / `rme_inner()` - Core scoring loops
- `mask_vectors()` - Creates input embeddings with masked positions
- Scorers: `CSD`, `ESD`, `JSD`, `MSD`, `HSD` (various distance metrics)

### Data Format

- Input: `data/<dataset>/all.json` (documents), `rel_info_full.json` (relation definitions)
- Output: Pickle files in result directory containing per-document scores

### Memory/Batch Control

Batch size is controlled at line ~1700 via `stride_length`. Current config targets ~20GB VRAM. To adjust:
- Increase `stride_length` for more throughput (higher VRAM)
- Remove `/= 2` to double max memory usage
