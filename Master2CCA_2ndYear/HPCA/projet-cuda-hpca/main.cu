#include "include/heston.cuh"
#include "include/variance_gamma.cuh"
#include "include/asian.cuh"
#include "include/hull_white.cuh"
#include <cstdio>

// Déclarations des launchers
void launch_heston_euler(const HestonParams&, double*, unsigned long);
void launch_heston_exact(const HestonParams&, double*, unsigned long);
void launch_heston_almost_exact(const HestonParams&, double*, unsigned long);
void launch_vg_mc(const VGParams&, double, double*, unsigned long);
void launch_simulate_SI(const AsianParams&, double*, double*, unsigned long);
void launch_nested_F(const AsianParams&, double*, double*, double*, unsigned long);
void launch_hw_bond(const HWParams&, double*, double*, unsigned long);
void launch_hw_zbc(const HWParams&, double*, unsigned long);

int main() {
    // -------- Projet 1 : Heston --------
    HestonParams hp{0.5, 0.1, 0.3, -0.5, 0.0, 1.0, 0.1, 1.0, 1000, 100000};
    double* d_pay;
    CUDA_CHECK(cudaMalloc(&d_pay, hp.M * sizeof(double)));
    launch_heston_euler(hp, d_pay, 42);
    CUDA_CHECK(cudaDeviceSynchronize());
    launch_heston_exact(hp, d_pay, 42);
    CUDA_CHECK(cudaDeviceSynchronize());
    launch_heston_almost_exact(hp, d_pay, 42);
    CUDA_CHECK(cudaDeviceSynchronize());
    cudaFree(d_pay);

    // -------- Projet 2 : VG + NN --------
    VGParams vp{0.5, -0.2, 0.2, 1.0, 100, 100000};
    double *d_vg;
    CUDA_CHECK(cudaMalloc(&d_vg, vp.M * sizeof(double)));
    launch_vg_mc(vp, 1.0, d_vg, 42);
    cudaFree(d_vg);
    // Dataset complet : voir scripts/generate_vg_dataset.cu

    // -------- Projet 3 : Asian --------
    AsianParams ap{100.0, 0.2, 1.0, 100, 256*256, 16};
    double *d_S, *d_I, *d_F;
    CUDA_CHECK(cudaMalloc(&d_S, ap.M * ap.N * sizeof(double)));
    CUDA_CHECK(cudaMalloc(&d_I, ap.M * ap.N * sizeof(double)));
    CUDA_CHECK(cudaMalloc(&d_F, ap.M * (ap.N - 1) * sizeof(double)));
    launch_simulate_SI(ap, d_S, d_I, 42);
    launch_nested_F(ap, d_S, d_I, d_F, 42);
    cudaFree(d_S); cudaFree(d_I); cudaFree(d_F);

    // -------- Projet 6 : Hull-White --------
    HWParams hw{1.0, 0.1, 0.012, 5.0, 10.0, exp(-0.1), 100000, 200};
    double *d_P, *d_f, *d_zbc;
    CUDA_CHECK(cudaMalloc(&d_P, hw.N_paths * sizeof(double)));
    CUDA_CHECK(cudaMalloc(&d_f, hw.N_paths * sizeof(double)));
    CUDA_CHECK(cudaMalloc(&d_zbc, hw.N_paths * sizeof(double)));
    launch_hw_bond(hw, d_P, d_f, 42);
    launch_hw_zbc(hw, d_zbc, 42);
    cudaFree(d_P); cudaFree(d_f); cudaFree(d_zbc);

    printf("Tout est OK.\n");
    return 0;
}