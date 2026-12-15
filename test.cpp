#define ODT_TEST
#ifdef USE_SPLAY
#include "splay.cpp"
#else
#include "solve.cpp"
#endif
#include <random>
#include <numeric>

int main() {
    mt19937_64 gen(896);
    int checked=0;
    for(int t=0;t<1500;++t) {
        int n=1+gen()%200;
        vector<i64> a(n);
        for(auto& v:a) v=gen()%((t%2)?5:1000000000)+1;
        ODT tree(a);
        vector<int> cut(n,1);
        cut[0]=0;
        [[maybe_unused]] int prev=0;
        for(int j=0;j<200;++j) {
            int l=gen()%n,r=gen()%n;
            if(l>r) swap(l,r);
            if(j%17==0) l=0,r=n-1;
            if(j%19==0) l=r;
            int op=(j<3?3:1+gen()%4);
            i64 x=op==3?1+gen()%(r-l+1):1+gen()%1000000000;
            i64 mod=j%7?gen()%1000000000+1:1;
            i64 expected=0;
            if(op==3) {
                vector<i64> b(a.begin()+l,a.begin()+r+1);
                sort(b.begin(),b.end());
                expected=b[x-1];
            }
            for(int i=l;i<=r;++i) {
                if(op==1) a[i]+=x;
                if(op==2) a[i]=x;
                if(op==4) {
                    i64 z=1;
                    for(int b=29;b>=0;--b) {
                        z=z*z%mod;
                        if((x>>b)&1) z=z*(a[i]%mod)%mod;
                    }
                    expected=(expected+z)%mod;
                }
            }
            auto dist=[&](int u,int v){
                return accumulate(cut.begin()+min(u,v)+1,cut.begin()+max(u,v)+1,0);
            };
#ifdef USE_SPLAY
            i64 visits=tree.visited+dist(l,r)+1;
            assert(tree.apply(op,l,r,x,mod)==expected && tree.visited==visits);
#else
            i64 moves=tree.moves+dist(prev,l)+dist(l,r);
            i64 head=tree.head+dist(0,l);
            i64 inside=tree.inside+dist(l,r);
            auto answer=tree.apply(op,l,r,x,mod);
            assert(answer==expected && moves==tree.moves && head==tree.head && inside==tree.inside);
#endif
            if(op<=2) {
                if(l) cut[l]=1;
                if(r+1<n) cut[r+1]=1;
                if(op==2) fill(cut.begin()+l+1,cut.begin()+r+1,0);
            }
            prev=r;
            checked+=op>=3;
        }
    }
    cout<<"300000 operations passed, "<<checked<<" queries\n";
}
