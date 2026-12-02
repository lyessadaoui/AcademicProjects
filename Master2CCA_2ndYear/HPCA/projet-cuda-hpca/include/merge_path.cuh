#ifndef MERGE_PATH_CUH
#define MERGE_PATH_CUH
#include "common.cuh"

__device__ __forceinline__ int merge_path_lookup(const int* A, int nA,
                                                 const int* B, int nB, int diag) {
    int Kx, Ky, Px, Py;
    if (diag > nA) { Kx = diag - nA; Ky = nA; Px = nA; Py = diag - nA; }
    else            { Kx = 0; Ky = diag; Px = diag; Py = 0; }
    while (true) {
        int off = abs(Ky - Py) / 2;
        int Qx = Kx + off, Qy = Ky - off;
        bool cond1 = (Qy >= 0) && (Qx <= nB) &&
                     (Qy == nA || Qx == 0 || A[Qy] > B[Qx - 1]);
        if (cond1) {
            bool cond2 = (Qx == nB) || (Qy == 0) || A[Qy - 1] <= B[Qx];
            if (cond2) {
                if (Qy < nA && (Qx == nB || A[Qy] <= B[Qx])) return A[Qy];
                else                                          return B[Qx];
            } else { Kx = Qx + 1; Ky = Qy - 1; }
        } else { Px = Qx - 1; Py = Qy + 1; }
    }
}
#endif