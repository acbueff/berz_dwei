### HPC Configuration

Designed for Berzelius cluster:

- SLURM job scheduler
- 2x40GB A100 GPUs typical
- 24-48 hour job timeouts
- Apptainer/Singularity containers
- Base path: `/proj/berzelius-aiics-real/users/x_anbue/`

### Environment Variables

```bash

exportHF_TOKEN="your_huggingface_token"

exportCUDA_HOME=/usr/local/cuda-12.8

exportPYTORCH_CUDA_ALLOC_CONF="expandable_segments:True,garbage_collection_threshold:0.6"

```
