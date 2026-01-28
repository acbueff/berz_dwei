# DWIE stuff using ModernBert

## How to run:
The two commands that need to be run are:
- `python EntitySubstituteTest.py 2 3 dwie all res/dwie modernbert 0`
- `python EntitySubstituteTest.py 2 3 dwieshred-4421 all res/dwieshred modernbert 0`

Known requirements are listed in `requirements.txt`, though it may be that only torch, transformers, and flash-attn are needed. The python version is probably 3.11.

The format for the commands is:

`python EntitySubstituteTest.py <max num_blanks> <max num_passes+1> <dataset> <dataset split> <output folder> <model> <start doc>`

So in case you need to change something like the output folder, swap `res/dwie` with the correct folder. If you need to restart after a certain document, change the start doc param from 0 to the last completed document. The pipeline will not redo work if it's present in the output folder, but it does need to process things in order to figure out that it has already completed the job.

I did not manage to find a way to intuitively change the batch size. This is controlled around line 1700 with the `stride_length` parameter. It generally controls the number of statements to be examined at a time, based roughly on how many expected tokens there are in a batch. Right now it's set up to take about 20GB of VRAM on the Stellar machines at maximum. You can increase it, though I have no way of explaining in what way it should be increased. You can also remove the `/= 2` portion, though that will double the maximum memory usage.

