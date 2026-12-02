#include "merge_path.cuh"

// Étape 1 : chaque bloc trouve son point de départ sur le chemin (partitionnement)
__global__ void partition_kernel(const int* A, int nA, const int* B, int nB,
                                 int* d_starts, int nb) {
    int blk = blockIdx.x;
    if (blk >= nb) return;
    int diag = (int)((long long)blk * (nA + nB) / nb);
    // Recherche du point (x,y) du chemin sur la diagonale diag
    int lo = 0, hi = diag;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        int x = mid, y = diag - mid;
        if (y < 0 || x > nA) { hi = mid; continue; }
        bool cond = (y == nB) || (x == 0) || (A[x - 1] <= B[y]);
        if (cond) hi = mid; else lo = mid + 1;
    }
    d_starts[blk] = lo;
}

// Étape 2 : chaque bloc fusionne son segment
__global__ void merge_large_kernel(const int* A, int nA, const int* B, int nB,
                                   int* M, const int* d_starts, int nb) {
    int blk = blockIdx.x;
    if (blk >= nb) return;
    int start = d_starts[blk];
    int end   = (blk + 1 < nb) ? d_starts[blk + 1] : (nA + nB);
    int y0 = start, x0 = 0;
    // Coordonnées du point de départ (x0,y0) avec x0+y0=start
    // On calcule x0 via recherche simple
    int lo = 0, hi = start;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        int y = start - mid;
        if (y < 0 || mid > nA) { hi = mid; continue; }
        bool cond = (y == nB) || (mid == 0) || (A[mid - 1] <= B[y]);
        if (cond) hi = mid; else lo = mid + 1;
    }
    x0 = lo; y0 = start - x0;
    for (int i = start + threadIdx.x; i < end; i += blockDim.x) {
        // prochain élément à écrire
        if (x0 >= nA)                 { M[i] = B[y0++]; }
        else if (y0 >= nB)            { M[i] = A[x0++]; }
        else if (A[x0] <= B[y0])      { M[i] = A[x0++]; }
        else                          { M[i] = B[y0++]; }
    }
}

void launch_merge_large(const int* A, int nA, const int* B, int nB, int* M,
                        int nb, int threads, int* d_starts) {
    partition_kernel<<<nb, 1>>>(A, nA, B, nB, d_starts, nb);
    merge_large_kernel<<<nb, threads>>>(A, nA, B, nB, M, d_starts, nb);
}