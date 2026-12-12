#include <iostream>
#include <vector>
#include <algorithm>

using namespace std;

void solve() {
    int n;
    cin >> n;

    vector<int> x(n), y(n);
    int max_x = 0, max_y = 0;
    for (int i = 0; i < n; ++i) {
        cin >> x[i] >> y[i];
        max_x = max(max_x, x[i]);
        max_y = max(max_y, y[i]);
    }

    int width = max_y + 1;
    vector<int> dp((max_x + 1) * width, 0);

    for (int i = 0; i < n; ++i) {
        dp[x[i] * width + y[i]]++;
    }

    for (int i = 1; i <= max_x; ++i) {
        for (int j = 1; j <= max_y; ++j) {
            int up = dp[(i - 1) * width + j];
            int left = dp[i * width + (j - 1)];
            dp[i * width + j] += max(up, left);
        }
    }

    cout << dp[max_x * width + max_y] << '\n';
}

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(NULL);

    int t;
    cin >> t;
    while (t--) {
        solve();
    }

    return 0;
}
