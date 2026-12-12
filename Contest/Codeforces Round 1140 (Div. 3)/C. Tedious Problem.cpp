#include <iostream>
#include <vector>
#include <string>
#include <algorithm>
#include <utility>

using namespace std;

void solve() {
    int n;
    long long x;
    cin >> n >> x;

    vector<long long> a(n);
    for (int i = 0; i < n; ++i) {
        cin >> a[i];
    }

    string ans(n, ' ');
    long long prev = 0;

    for (int i = 0; i < n; ++i) {
        pair<long long, char> opts[3] = {
            {a[i], '-'},
            {a[i] + x, '+'},
            {a[i] * x, '*'}
        };
        sort(opts, opts + 3);

        bool found = false;
        for (int j = 0; j < 3; ++j) {
            if (opts[j].first >= prev) {
                prev = opts[j].first;
                ans[i] = opts[j].second;
                found = true;
                break;
            }
        }

        if (!found) {
            cout << -1 << '\n';
            return;
        }
    }

    cout << ans << '\n';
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
