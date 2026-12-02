#include "merge_path.cuh"

__global__ void merge_small_kernel(const int* A, int nA, const int* B, int nB, int* M) {
    int i = threadIdx.x;
    if (i >= nA + nB) return;
    M[i] = merge_path_lookup(A, nA, B, nB, i);
}

void launch_merge_small(const int* A, int nA, const int* B, int nB, int* M) {
    merge_small_kernel<<<1, nA + nB>>>(A, nA, B, nB, M);
}