#let ink = rgb("#152941")
#let teal = rgb("#006b63")
#let red = rgb("#a4461e")
#let E = math.bb("E")
#let P = math.bb("P")
#let sans = ("Arial", "Microsoft YaHei")
#let label(body) = text(font:sans, size:9.5pt, fill:teal,body)
#let tag(body) = text(font:sans,weight:"bold",fill:teal,body)
#let panel(body)=block(width:100%,inset:10pt,fill:rgb("#eff7f5"),stroke:(left:2pt+teal),body)
#let title(body)=block(above:4pt,below:9pt)[#text(font:sans,size:21pt,hyphenate:false,weight:"bold",fill:ink,body)]
#let article(lang,body)={
  let zh=lang=="zh"
  set page(paper:"a4",margin:(x:23mm,y:23mm),
    header:[#label[CF896C   /   #if zh [随机区间算法] else [Random interval algorithms]] #h(1fr) #label[#if zh [研究稿   ·   2026 年 12 月 15 日] else [Preprint   ·   15 December 2026]]
    #v(-4pt)
    #line(length:100%,stroke:0.6pt+teal)],
    footer:context [#line(length:100%,stroke:0.4pt+luma(180))
    #v(-4pt)
    #label[#link("https://github.com/BantMetor/linear-expected-time-odt")[BantMetor / linear-expected-time-odt]] #h(1fr) #label[#counter(page).display("1") / #counter(page).final().first()]])
  set text(font:("Libertinus Serif","SimSun"),lang:lang,fill:ink,size:if zh {13pt} else {12.1pt})
  set par(justify:true,leading:if zh {0.93em} else {0.68em},spacing:0.84em)
  show heading: set text(font:sans,fill:teal,size:15pt,weight:"bold")
  show heading: set block(above:13pt,below:9pt)
  show math.equation.where(block:true): set block(above:0.62em,below:0.62em)
  show link: set text(fill:teal)
  body
}
#let results(zh)={
  set text(size:10.5pt)
  table(columns:(1.1fr,1.45fr,1fr),align:(left,left,center),stroke:none,
    fill:(x,y)=>if y==0 {rgb("#dbeeea")} else if y==2 {rgb("#f2f5f7")},
    inset:6pt,
    ..(if zh {([实现],[如何找到左端点],[期望总时间])} else {([Implementation],[Search for the left endpoint],[Expected total])}),
    [`std::set`],if zh [按段起点做前驱查询] else [Predecessor by run start],[$O(n log log n)$],
    if zh [表头链表] else [Head scan],if zh [每次从第一段出发] else [Restart at the first run],[$Theta(n log n)$],
    if zh [#tag[移动指针链表]] else [#tag[Moving finger]],if zh [从上次右端点所在段出发] else [Resume at the last right endpoint],[#tag[$Theta(n)$]])
}
#let chart(zh)={
  let rows=csv("scaling.csv").slice(1)
  set text(font:sans,size:9pt)
  block(width:100%,height:137pt)[
    #for y in range(0,41,step:10) {
      place(top+left,dx:0pt,dy:100pt-y*2.4pt,box(width:18pt,align(right,str(y))))
      place(top+left,dx:26pt,dy:105pt-y*2.4pt,line(length:333pt,stroke:0.45pt+luma(198)))
    }
    #for (j,row) in rows.enumerate() {
      let x=26pt+37pt*j
      place(top+left,dx:x - 12pt,dy:110pt,box(width:24pt,align(center,str(j+8))))
      for (col,color) in ((2,red),(3,teal)) {
        let y=105pt - float(row.at(col))*2.4pt
        if j>0 {
          let old=105pt - float(rows.at(j - 1).at(col))*2.4pt
          place(top+left,line(start:(x - 37pt,old),end:(x,y),stroke:1.5pt+color))
        }
        place(top+left,dx:x - 2pt,dy:y - 2pt,circle(radius:2pt,fill:color))
        if j==9 {
          place(top+left,dx:x+7pt,dy:y - 5pt,text(fill:color,weight:"bold",
            if col==2 {if zh [表头] else [Head]} else {if zh [移动指针] else [Finger]}))
        }
      }
    }
    #place(top+left,dx:173pt,dy:122pt,[$log_2 n$])
  ]
}
#let refs(zh)={
  set text(size:9.4pt)
  set par(leading:0.48em,spacing:0.45em)
  tag(if zh [参考文献] else [References])
  parbreak()
  [1. Codeforces. #link("https://codeforces.com/problemset/problem/896/C")[896C. Willem, Chtholly and Seniorious]. 2017.]
  parbreak()
  [2. Luogu. #link("https://www.luogu.com.cn/article/gyxbe23s")[CF896C, ordered-set and list bounds]. #link("https://www.luogu.com.cn/article/umiw1fwp")[Linked-list implementation]. (In Chinese.)]
  parbreak()
  [3. M. Blum et al. #link("https://doi.org/10.1016/S0022-0000(73)80033-9")[Time bounds for selection]. J. Comput. Syst. Sci. 7, 1973, 448–461.]
  parbreak()
  [4. S. Huddleston and K. Mehlhorn. #link("https://people.mpi-inf.mpg.de/~mehlhorn/ftp/Huddleston-Mehlhorn-ActaInformatica.pdf")[A new data structure for representing sorted lists]. Acta Informatica 17, 1982, 157–184.]
  parbreak()
  [5. R. Cole. #link("https://doi.org/10.1137/S009753979732699X")[On the Dynamic Finger Conjecture for Splay Trees. Part II: The Proof]. SIAM J. Comput. 30, 2000.]
}
