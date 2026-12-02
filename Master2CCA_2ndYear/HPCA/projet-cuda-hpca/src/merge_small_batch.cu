#include "merge_path.cuh"

__global__ void merge_small_batch_kernel(const int* A, const int* B, int* M,
                                         int d, int num_arrays) {
    int Qt   = threadIdx.x / d;
    int tidx = threadIdx.x - Qt * d;
    int gbx  = Qt + blockIdx.x * (blockDim.x / d);
    if (gbx >= num_arrays) return;
    const int* Ai = A + gbx * d;
    const int* Bi = B + gbx * d;
    int* Mi = M + gbx * (2 * d);
    Mi[tidx] = merge_path_lookup(Ai, d, Bi, d, tidx);
}

void launch_merge_small_batch(const int* A, const int* B, int* M,
                              int d, int num_arrays, int blocks, int tpb) {
    merge_small_batch_kernel<<<blocks, tpb>>>(A, B, M, d, num_arrays);
}