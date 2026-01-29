#!/bin/bash
#SBATCH -A berzelius-2025-264
#SBATCH --partition=berzelius
#SBATCH --nodes=1
#SBATCH --gpus-per-node=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=48:00:00
#SBATCH -J modernbert-dwie
#SBATCH -o /home/x_anbue/berz_dwei/logs/modernbert_dwie_%j.out
#SBATCH -e /home/x_anbue/berz_dwei/logs/modernbert_dwie_%j.err

set -euo pipefail

# ============================================================================
# ModernBERT DWIE Entity Substitution Experiments
# ============================================================================
# Runs Riley Capshaw's EntitySubstituteTest pipeline on DWIE datasets.
# See: https://github.com/rcapshaw/modernbert-dwie
#
# This script runs BOTH experiments sequentially:
#   1. dwie dataset
#   2. dwieshred-4421 dataset
#
# Outputs: Pickle files in modernbert-dwie/res/dwie/ and res/dwieshred/
# ============================================================================

# === CONFIGURATION ===
# Adjust this path to where the repo is located on Berzelius
PROJECT_DIR="/home/x_anbue/berz_dwei"
LOGS_DIR="${PROJECT_DIR}/logs"

# === Environment Setup ===
export HF_TOKEN="${HF_TOKEN:-}"
export HF_HOME="/proj/berzelius-aiics-real/users/x_anbue/.huggingface_cache"
export HF_DATASETS_CACHE="/proj/berzelius-aiics-real/users/x_anbue/.huggingface_cache/datasets"
export PYTORCH_CUDA_ALLOC_CONF="expandable_segments:True,garbage_collection_threshold:0.6"

if [ -z "${HF_TOKEN:-}" ]; then
  echo "WARNING: HF_TOKEN is not set; access to gated models may fail."
fi

# Create logs directory
mkdir -p "$LOGS_DIR"

echo "=============================================="
echo "ModernBERT DWIE Entity Substitution Pipeline"
echo "=============================================="
echo "Job ID: $SLURM_JOB_ID"
echo "Node: $SLURMD_NODENAME"
echo "Start time: $(date)"
echo "Project directory: $PROJECT_DIR"
echo "=============================================="
echo ""

# GPU info
echo "GPU Information:"
nvidia-smi || true
echo ""

# Navigate to the modernbert-dwie directory (Riley's code)
cd "${PROJECT_DIR}/modernbert-dwie"
echo "Working directory: $(pwd)"
echo ""

# Verify data exists
echo "Checking data availability..."
[ -d "data/dwie" ] && echo "✓ Found data/dwie" || echo "ERROR: data/dwie not found"
[ -d "data/dwieshred-4421" ] && echo "✓ Found data/dwieshred-4421" || echo "ERROR: data/dwieshred-4421 not found"
echo ""

# === Experiment 1: DWIE ===
echo "=============================================="
echo "Experiment 1: DWIE dataset"
echo "=============================================="
echo "Command: python EntitySubstituteTest.py 2 3 dwie all res/dwie modernbert 0"
echo "Start: $(date)"
echo ""

python EntitySubstituteTest.py 2 3 dwie all res/dwie modernbert 0

DWIE_EXIT=$?
echo ""
echo "DWIE experiment finished with exit code: $DWIE_EXIT"
echo "End: $(date)"
echo ""

# === Experiment 2: DWIE-shred ===
echo "=============================================="
echo "Experiment 2: DWIE-shred dataset"
echo "=============================================="
echo "Command: python EntitySubstituteTest.py 2 3 dwieshred-4421 all res/dwieshred modernbert 0"
echo "Start: $(date)"
echo ""

python EntitySubstituteTest.py 2 3 dwieshred-4421 all res/dwieshred modernbert 0

DWIESHRED_EXIT=$?
echo ""
echo "DWIE-shred experiment finished with exit code: $DWIESHRED_EXIT"
echo "End: $(date)"
echo ""

# === Summary ===
echo "=============================================="
echo "Pipeline Complete"
echo "=============================================="
echo "DWIE exit code: $DWIE_EXIT"
echo "DWIE-shred exit code: $DWIESHRED_EXIT"
echo "End time: $(date)"
echo ""
echo "Output locations:"
echo "  - ${PROJECT_DIR}/modernbert-dwie/res/dwie/"
echo "  - ${PROJECT_DIR}/modernbert-dwie/res/dwieshred/"

if [ $DWIE_EXIT -eq 0 ] && [ $DWIESHRED_EXIT -eq 0 ]; then
  echo ""
  echo "✅ All experiments completed successfully!"
  exit 0
else
  echo ""
  echo "❌ One or more experiments failed"
  exit 1
fi
