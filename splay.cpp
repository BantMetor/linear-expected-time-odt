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

class ODT {
    struct Node {
        int l=0,r=0,p=0,ch[2]={};
        i64 v=0;
    };
    vector<Node> a; // slot i+1 is used exactly when a run starts at i
    vector<Item> items;
    int root=0;
    void attach(int p,int d,int u) {
        a[p].ch[d]=u;
        if(u) a[u].p=p;
    }
    void rotate(int u) {
        ++rotations;
        int p=a[u].p,g=a[p].p,d=(a[p].ch[1]==u);
        if(g) attach(g,a[g].ch[1]==p,u);
        else {root=u; a[u].p=0;}
        attach(p,d,a[u].ch[!d]);
        attach(u,!d,p);
    }
    void splay(int u) {
        while(a[u].p) {
            int p=a[u].p,g=a[p].p;
            if(g) rotate((a[g].ch[1]==p)==(a[p].ch[1]==u)?p:u);
            rotate(u);
        }
    }
    void locate(int x) {
        int u=root;
        while(x<a[u].l || x>a[u].r) {
            ++edges;
            u=a[u].ch[x>a[u].r];
            assert(u);
        }
        splay(u);
    }
    // Split the root, insert the new successor as a leaf, then splay it.
    void split(int x) {
        if(x==a[root].l) return;
        int u=x+1,p=root,d=1;
        a[u]={x,a[root].r,0,{0,0},a[root].v};
        a[root].r=x-1;
        while(a[p].ch[d]) {++edges; p=a[p].ch[d]; d=0;}
        attach(p,d,u);
        splay(u);
    }
    // The left subtree exists. Join through its maximum, the predecessor.
    void erase_root() {
        int right=a[root].ch[1];
        root=a[root].ch[0];
        assert(root);
        a[root].p=0;
        int u=root;
        while(a[u].ch[1]) {++edges; u=a[u].ch[1];}
        splay(u);
        attach(root,1,right);
    }
public:
    i64 edges=0,rotations=0,visited=0;
    explicit ODT(const vector<i64>& values):a(values.size()+1) {
        // Start empty and insert descending keys at the minimum.
        for(int i=int(values.size())-1;i>=0;--i) {
            int u=i+1;
            a[u]={i,i,0,{0,0},values[i]};
            if(root) attach(root,0,u); else root=u;
            splay(u);
        }
        rotations=0; // statistics start after initialization
    }
    i64 apply(int op,int l,int r,i64 x,i64 mod=1) {
        locate(l);
        if(op<=2) split(l);
        const int first=root;
        i64 ans=0;
        items.clear();
        for(;;) {
            ++visited;
            if(op<=2 && a[root].r>r) {
                int old=root;
                split(r+1);
                splay(old);
            }
            Node& z=a[root];
            int end=z.r;
            int w=min(r,end)-max(l,z.l)+1;
            if(op==1) z.v+=x;
            if(op==2) {
                if(root!=first) {
                    erase_root();
                    assert(root==first);
                    a[root].r=end;
                }
                a[root].v=x;
            }
            if(op==3) items.push_back({z.v,w});
            if(op==4) ans=(ans+w*power(z.v,x,mod))%mod;
            if(end>=r) break;
            locate(end+1);
        }
        assert(a[root].l<=r && r<=a[root].r);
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
    cerr<<"edges="<<tree.edges<<" rotations="<<tree.rotations<<" visited="<<tree.visited<<'\n';
#endif
}
#endif
