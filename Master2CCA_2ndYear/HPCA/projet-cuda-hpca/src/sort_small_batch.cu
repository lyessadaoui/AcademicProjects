#include "common.cuh"

__device__ void bitonic_sort_block(int* s, int n, int tid) {
    for (int k = 2; k <= n; k <<= 1) {
        for (int j = k >> 1; j > 0; j >>= 1) {
            int ixj = tid ^ j;
            if (ixj > tid) {
                bool asc = ((tid & k) == 0);
                if ((s[tid] > s[ixj]) == asc) {
                    int t = s[tid]; s[tid] = s[ixj]; s[ixj] = t;
                }
            }
            __syncthreads();
        }
    }
}

__global__ void sort_small_batch_kernel(int* M, int d, int num_arrays) {
    int Qt   = threadIdx.x / d;
    int tidx = threadIdx.x - Qt * d;
    int gbx  = Qt + blockIdx.x * (blockDim.x / d);
    if (gbx >= num_arrays) return;
    int* arr = M + gbx * d;
    extern __shared__ int s[];
    s[Qt * d + tidx] = arr[tidx];
    __syncthreads();
    // Tri par sous-groupe de d threads
    int* sub = s + Qt * d;
    for (int k = 2; k <= d; k <<= 1) {
        for (int j = k >> 1; j > 0; j >>= 1) {
            int ixj = tidx ^ j;
            if (ixj > tidx) {
                bool asc = ((tidx & k) == 0);
                if ((sub[tidx] > sub[ixj]) == asc) {
                    int t = sub[tidx]; sub[tidx] = sub[ixj]; sub[ixj] = t;
                }
            }
            __syncthreads();
        }
    }
    arr[tidx] = sub[tidx];
}

void launch_sort_small_batch(int* M, int d, int num_arrays, int blocks, int tpb) {
    size_t shmem = tpb * sizeof(int);
    sort_small_batch_kernel<<<blocks, tpb, shmem>>>(M, d, num_arrays);
}