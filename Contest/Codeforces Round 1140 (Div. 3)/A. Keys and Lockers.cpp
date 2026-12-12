#include <iostream>
#include <algorithm>

using namespace std;

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(NULL);

    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        int ans = 100; // Greater than the max possible locker number (15)
        
        for (int i = 0; i < n; ++i) {
            int a;
            cin >> a;
            if (a % 3 != 2) {
                ans = min(ans, a);
            }
        }
        
        if (ans == 100) {
            cout << -1 << '\n';
        } else {
            cout << ans << '\n';
        }
    }
    
    return 0;
}
