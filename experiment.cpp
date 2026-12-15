#define ODT_TEST
#include "solve.cpp"
#include <random>

int main() {
    mt19937_64 gen(896);
    cout<<"n,trials,head_to_l_per_op,finger_to_l_per_op,l_to_r_per_op\n";
    for(int n=256;n<=131072;n*=2) {
        i64 h=0,f=0,s=0;
        constexpr int trials=64;
        for(int t=0;t<trials;++t) {
            ODT tree(vector<i64>(n,1));
            for(int i=0;i<n;++i) {
                int op=1+gen()%4;
                int l=gen()%n;
                int r=gen()%n;
                if(l>r) swap(l,r);
                tree.apply(op,l,r,1,7);
            }
            h+=tree.head;
            f+=tree.moves-tree.inside;
            s+=tree.inside;
        }
        double d=double(n)*trials;
        cout<<n<<','<<trials<<','<<h/d<<','<<f/d<<','<<s/d<<'\n';
    }
}
