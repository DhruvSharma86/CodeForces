#include <iostream>
#include <vector>
#include <algorithm>
#include <queue>

using namespace std;

void solve() {
    int n, m, s;
    cin >> n >> m >> s;

    vector<long long> h(n + 1);
    for (int i = 1; i <= n; ++i) {
        cin >> h[i];
    }

    vector<vector<int>> adj(n + 1);
    for (int i = 0; i < m; ++i) {
        int u, v;
        cin >> u >> v;
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    for (int i = 1; i <= n; ++i) {
        sort(adj[i].begin(), adj[i].end(), [&](int a, int b) {
            return h[a] < h[b];
        });
    }

    vector<int> dist(n + 1, -1);
    vector<int> ptr(n + 1, 0);
    queue<int> q;

    dist[s] = 0;
    q.push(s);

    while (!q.empty()) {
        int u = q.front();
        q.pop();

        for (int v : adj[u]) {
            if (h[v] > h[u]) {
                break;
            }

            if (dist[v] == -1) {
                dist[v] = dist[u] + 1;
                q.push(v);
            }

            long long max_h = 2 * h[u] - h[v];
            while (ptr[v] < (int)adj[v].size() && h[adj[v][ptr[v]]] <= max_h) {
                int k = adj[v][ptr[v]];
                if (dist[k] == -1) {
                    dist[k] = dist[u] + 1;
                    q.push(k);
                }
                ptr[v]++;
            }
        }
    }

    for (int i = 1; i <= n; ++i) {
        cout << dist[i] << (i == n ? '\n' : ' ');
    }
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
