#include <iostream>
#include <string>

using namespace std;

bool is_horizontal(char c) {
    return c == 'L' || c == 'R';
}

void solve() {
    int n;
    cin >> n;
    string s;
    cin >> s;

    long long ans = 0;
    long long points_on_line = 2;

    for (int i = 1; i < n; ++i) {
        if (is_horizontal(s[i]) == is_horizontal(s[i - 1])) {
            if (s[i] != s[i - 1]) {
                ans += (points_on_line - 1);
            }
            points_on_line++;
        } else {
            points_on_line = 2;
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
