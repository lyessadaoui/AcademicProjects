#include "../include/variance_gamma.cuh"
#include <vector>
#include <fstream>
#include <string>

int main() {
    std::vector<double> kappas = {0.1, 0.5, 1.0};
    std::vector<double> thetas = {-0.3, -0.1, 0.1, 0.3};
    std::vector<double> sigmas = {0.1, 0.2, 0.3};
    std::vector<double> maturities = {0.5, 1.0, 2.0};
    std::vector<double> strikes = {0.8, 0.9, 1.0, 1.1, 1.2};

    int M = 100000, N = 100;

    for (double T : maturities) {
        for (double K : strikes) {
            std::string fn = "data/vg_prices_T" + std::to_string(T) +
                             "_K" + std::to_string(K) + ".csv";
            std::ofstream f(fn);
            f << "kappa,theta,sigma,price,ci_low,ci_high\n";
            for (double kappa : kappas) {
                for (double theta : thetas) {
                    for (double sigma : sigmas) {
                        VGParams p{kappa, theta, sigma, T, N, M};
                        double *d_prices;
                        CUDA_CHECK(cudaMalloc(&d_prices, M * sizeof(double)));
                        launch_vg_mc(p, K, d_prices, 1234);
                        CUDA_CHECK(cudaDeviceSynchronize());
                        std::vector<double> h(M);
                        CUDA_CHECK(cudaMemcpy(h.data(), d_prices, M*sizeof(double),
                                              cudaMemcpyDeviceToHost));
                        double m = 0, v = 0;
                        for (double x : h) m += x;
                        m /= M;
                        for (double x : h) v += (x - m) * (x - m);
                        v /= (M - 1);
                        double ci = 1.96 * sqrt(v / M);
                        f << kappa << "," << theta << "," << sigma << ","
                          << m << "," << m - ci << "," << m + ci << "\n";
                        cudaFree(d_prices);
                    }
                }
            }
            f.close();
        }
    }
    return 0;
}