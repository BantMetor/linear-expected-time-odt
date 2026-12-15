#include <algorithm>
#include <cassert>
#include <iostream>
#include <list>
#include <vector>
using namespace std;
using i64 = long long;
struct Item { i64 v; int w; };

// Select by cumulative weight. Pivot selection always counts records.
i64 select_k(Item* a, int n, int k, bool weighted=true) {
    auto less_value=[](Item x,Item y){return x.v<y.v;};
    for (;;) {
        if(n<=5) {
            sort(a,a+n,less_value);
            for(int i=0;i<n;++i)
                if((k-=weighted?a[i].w:1)<=0) return a[i].v;
            abort();
        }
        int groups=0;
        for(int i=0;i<n;i+=5) {
            int j=min(n,i+5);
            sort(a+i,a+j,less_value);
            swap(a[groups++],a[(i+j)/2]);
        }
        i64 pivot=select_k(a,groups,(groups+1)/2,false);
        int lo=0,hi=n,left=0,equal=0;
        for(int i=0;i<hi;) {
            int w=weighted?a[i].w:1;
            if(a[i].v<pivot) {left+=w; swap(a[lo++],a[i++]);}
            else if(a[i].v>pivot) swap(a[i],a[--hi]);
            else {equal+=w; ++i;}
        }
        if(k<=left) n=lo;
        else if(k<=left+equal) return pivot;
        else {a+=hi; n-=hi; k-=left+equal;}
    }
}
i64 power(i64 a,i64 x,i64 mod) {
    i64 ans=1%mod;
    for(a%=mod;x;x>>=1,a=a*a%mod)
        if(x&1) ans=ans*a%mod;
    return ans;
}

struct Run {int l,r; i64 v;};
class ODT {
    list<Run> runs;
    using It=list<Run>::iterator;
    It finger;
    vector<Item> items;
    int rank0=0; // number of boundaries to the left of the finger
    It locate(int x) {
        while(finger->l>x) {--finger; --rank0; ++moves;}
        while(finger->r<x) {++finger; ++rank0; ++moves;}
        return finger;
    }
    // Keep the old node as the left piece. Called only on the finger.
    void split(int x) {
        if(x==finger->l) return;
        Run right{x,finger->r,finger->v};
        finger->r=x-1;
        finger=runs.insert(next(finger),right);
        ++rank0;
    }
public:
    i64 moves=0,head=0,inside=0;
    explicit ODT(const vector<i64>& a) {
        for(int i=0;i<int(a.size());++i) runs.push_back({i,i,a[i]});
        finger=runs.begin();
    }
    // Zero-based inclusive endpoints. The finger finishes on the run of r.
    i64 apply(int op,int l,int r,i64 x,i64 y=1) {
        locate(l);
        head+=rank0;
        if(op<=2) split(l);
        auto first=finger;
        int start=rank0;
        locate(r);
        inside+=rank0-start;
        auto stop=next(finger);
        if(op<=2 && r<finger->r) {
            stop=runs.insert(stop,{r+1,finger->r,finger->v});
            finger->r=r;
        }
        if(op==2) {
            finger=first;
            rank0=start;
            runs.erase(next(first),stop);
            *first={l,r,x};
            return 0;
        }
        i64 ans=0;
        items.clear();
        for(auto it=first;it!=stop;++it) {
            int w=min(it->r,r)-max(it->l,l)+1;
            if(op==1) it->v+=x;
            if(op==3) items.push_back({it->v,w});
            if(op==4) ans=(ans+w*power(it->v,x,y))%y;
        }
        if(op==3) return select_k(items.data(),int(items.size()),int(x));
        return ans;
    }
};

#ifndef ODT_TEST
int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n,m;
    i64 seed,vmax;
    if(!(cin>>n>>m>>seed>>vmax)) return 1;
    auto rnd=[&](){i64 v=seed;seed=(seed*7+13)%1000000007;return v;};
    vector<i64> a(n);
    for(auto& z:a) z=rnd()%vmax+1;
    ODT tree(a);
    for(int i=0;i<m;++i) {
        int op=int(rnd()%4)+1;
        int l=int(rnd()%n);
        int r=int(rnd()%n);
        if(l>r) swap(l,r);
        i64 x=rnd()%(op==3?r-l+1:vmax)+1;
        i64 y=op==4?rnd()%vmax+1:1;
        i64 ans=tree.apply(op,l,r,x,y);
        if(op>=3) cout<<ans<<'\n';
    }
#ifdef STATS
    cerr<<"head_to_l="<<tree.head<<" finger_to_l="<<tree.moves-tree.inside
        <<" l_to_r="<<tree.inside<<'\n';
#endif
}
#endif
