#define ODT_TEST
#define ODT ListODT
#define Item ListItem
#define select_k list_select
#define power list_power
#include "solve.cpp"
#undef ODT
#undef Item
#undef select_k
#undef power
#include "splay.cpp"
#include <random>
#include <numeric>

int main() {
    constexpr int n=16384, trials=24;
    mt19937_64 rng(20261215);
    cout<<"mode,n,k,trials,list_distance,tree_edges,tree_rotations,runs\n";
    for(int k:{0,4,16,64,256,1024,4096,16384}) {
        i64 dist=0,edges=0,rot=0,vis=0;
        for(int t=0;t<trials;++t) {
            vector<i64> a(n);
            iota(a.begin(),a.end(),1);
            ListODT lst(a);
            ODT tree(a);
            for(int j=0;j<n;++j) {
                int l,r;
                if(k==0) {
                    l=rng()%n; r=rng()%n;
                    if(l>r) swap(l,r);
                } else if(rng()%k==0) {
                    l=0; r=n-1;
                } else {
                    l=r=rng()%k;
                }
                int op=1+rng()%4;
                auto x=lst.apply(op,l,r,1,7);
                auto y=tree.apply(op,l,r,1,7);
                if(x!=y) return 1;
            }
            if(lst.inside+n!=tree.visited) return 2;
            dist+=lst.moves-lst.inside;
            edges+=tree.edges;
            rot+=tree.rotations;
            vis+=tree.visited;
        }
        double d=double(n)*trials;
        cout<<(k?"mixture":"uniform")<<','<<n<<','<<k<<','<<trials<<','
            <<dist/d<<','<<edges/d<<','<<rot/d<<','<<vis/d<<'\n'<<flush;
    }
}
