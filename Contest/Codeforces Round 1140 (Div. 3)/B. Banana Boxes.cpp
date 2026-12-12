#include <iostream>
#include <vector>
#include <cmath>

using namespace std;

void solve() {
    int n;
    cin >> n;

    vector<int> pos(n + 1);
    for (int i = 1; i <= n; ++i) {
        int p;
        cin >> p;
        pos[p] = i;
    }

    long long total_dist = 0;
    int curr = 1;

    for (int val = n; val >= 1; --val) {
        total_dist += abs(curr - pos[val]);
        curr = pos[val];
    }

    cout << total_dist << '\n';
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
