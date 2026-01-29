#!/bin/bash
#SBATCH -A berzelius-2025-264
#SBATCH --partition=berzelius
#SBATCH --nodes=1
#SBATCH --gpus-per-node=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=48:00:00
#SBATCH -J dwie
#SBATCH -o /home/x_anbue/berz_dwei/logs/dwie_%j.out
#SBATCH -e /home/x_anbue/berz_dwei/logs/dwie_%j.err

set -euo pipefail

# ModernBERT on DWIE dataset (can run in parallel with dwieshred)

PROJECT_DIR="/home/x_anbue/berz_dwei"
mkdir -p "${PROJECT_DIR}/logs"

export HF_TOKEN="${HF_TOKEN:-}"
export HF_HOME="/proj/berzelius-aiics-real/users/x_anbue/.huggingface_cache"
export HF_DATASETS_CACHE="/proj/berzelius-aiics-real/users/x_anbue/.huggingface_cache/datasets"
export PYTORCH_CUDA_ALLOC_CONF="expandable_segments:True,garbage_collection_threshold:0.6"

echo "Job ID: $SLURM_JOB_ID | Node: $SLURMD_NODENAME | Start: $(date)"
nvidia-smi || true

cd "${PROJECT_DIR}/modernbert-dwie"
python EntitySubstituteTest.py 2 3 dwie all res/dwie modernbert 0

echo "DWIE complete | Exit: $? | End: $(date)"
