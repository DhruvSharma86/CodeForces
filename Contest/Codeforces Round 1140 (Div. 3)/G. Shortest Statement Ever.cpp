#include <iostream>
#include <vector>

using namespace std;

constexpr int MAXN = 5000000;
constexpr int MOD = 1000000007;

int pref_phi[MAXN + 1];
int pref_h[MAXN + 1];

void precompute() {
    vector<int> phi(MAXN + 1);
    vector<int> primes;
    vector<bool> is_comp(MAXN + 1, false);

    phi[1] = 1;
    for (int i = 2; i <= MAXN; ++i) {
        if (!is_comp[i]) {
            primes.push_back(i);
            phi[i] = i - 1;
        }
        for (int p : primes) {
            long long next_val = 1LL * i * p;
            if (next_val > MAXN) break;
            is_comp[next_val] = true;
            if (i % p == 0) {
                phi[next_val] = phi[i] * p;
                break;
            } else {
                phi[next_val] = phi[i] * (p - 1);
            }
        }
    }

    for (int i = 1; i <= MAXN; ++i) {
        int h_val = (i % 2 == 0) ? (2 * phi[i]) % MOD : phi[i];
        pref_phi[i] = (pref_phi[i - 1] + phi[i]) % MOD;
        pref_h[i] = (pref_h[i - 1] + h_val) % MOD;
    }
}

void solve() {
    int n;
    cin >> n;

    long long ans = 0;
    for (int l = 1, r; l <= n; l = r + 1) {
        int v = n / l;
        r = n / v;

        long long sum_phi = pref_phi[r] - pref_phi[l - 1];
        if (sum_phi < 0) sum_phi += MOD;

        long long sum_h = pref_h[r] - pref_h[l - 1];
        if (sum_h < 0) sum_h += MOD;

        long long v3 = (1LL * v * v % MOD) * v % MOD;
        long long w = (v + 1) / 2;
        long long w3 = (1LL * w * w % MOD) * w % MOD;

        ans = (ans + sum_phi * v3 + sum_h * w3) % MOD;
    }

    cout << ans << '\n';
}

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(NULL);

    precompute();

    int t;
    cin >> t;
    while (t--) {
        solve();
    }

    return 0;
}
