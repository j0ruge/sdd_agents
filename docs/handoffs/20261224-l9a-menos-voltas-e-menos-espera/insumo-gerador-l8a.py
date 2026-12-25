# compara docs_checklist_rows com o markdown-it: so conta documento em que o leitor de referencia ve UMA tabela Status
import sys,random,subprocess,os,tempfile,re,collections
from concurrent.futures import ThreadPoolExecutor
from markdown_it import MarkdownIt
SDD,N,SEED=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); random.seed(SEED); R=random
md=MarkdownIt('commonmark').enable('table')
M='<!-- sdd:docs-checklist -->'
def table(st,ind=''): return [ind+l for l in('| Área | Documento | Status | Evidência |','|---|---|---|---|',f'| Guia | README.md | {st} | x |')]
def example():
    """bloco de codigo (cercado ou recuado), solto ou dentro de lista/citacao, com ou sem a marca"""
    body=(([M] if R.random()<.35 else [])+table('✅')) if R.random()<.85 else ['texto']
    if R.random()<.2: body=['```']+body if R.random()<.5 else body+['','| a | b |']
    f=R.choice(['```','~~~','````','~~~~']); info=R.choice(['','md','markdown'])
    kind=R.choice(['fence']*5+['indent']); lead=R.choice(['','',' ','  ','   '])
    if kind=='fence': blk=[f+info]+body+[f if R.random()<.93 else f+R.choice(['~','`'])[:1]]
    else: blk=['    '+l for l in body]
    if R.random()<.15: blk=[l if i==0 else ('' if R.random()<.1 else l) for i,l in enumerate(blk)]
    pre=[]
    for _ in range(R.choice([0,1,1,1,2,2,3])):
        m=R.choice(['- ','* ','+ ','1. ','10. ','1) ','-   ','> ','2. '])
        if m=='> ': blk=['> '+l for l in blk]; continue
        pad=' '*len(m)
        if R.random()<.55: blk=[m+blk[0]]+[(pad+l) if l else l for l in blk[1:]]
        else: blk=[m+'item']+([''] if R.random()<.5 else [])+[(pad+l) if l else l for l in blk]
    return [lead+l if l else l for l in blk]
def doc():
    pend=R.random()<.6; st=R.choice(['pend','✗','','talvez']) if pend else '✅'
    marked=R.random()<.5; L=['# Docs','']
    for _ in range(R.choice([1,1,2,3])): L+=example()+R.choice([[''],[''],['','texto',''],[]])
    if L[-1]!='': L+=R.choice([[''],['## Checklist'],['texto','']])
    ind=R.choice(['']*6+[' ','   '])
    L+=([M] if marked else [])+table(st,ind)
    if R.random()<.3: L+=['']+example()
    t='\n'.join(L)+'\n'
    return t,pend,marked
def oracle(t,marked):
    tk=md.parse(t); tabs=[]; 
    for i,x in enumerate(tk):
        if x.type=='table_open':
            hdr=[y.content.strip() for y in tk[i:i+40] if y.type=='inline'][:4]
            if 'Status' in hdr: tabs.append(x)
    if len(tabs)!=1 or tabs[0].level!=0: return None
    if marked:
        a=tabs[0].map[0]; Ls=t.split('\n')
        if Ls[a-1].strip()!=M: return None
        if not any(x.type=='html_block' and x.level==0 and x.map[0]<=a-1<x.map[1] for x in tk): return None
    # o estado esperado sai da tabela que o leitor de referencia mostra, nunca da que o gerador quis escrever
    i=tk.index(tabs[0]); cells=[]
    for y in tk[i+1:]:
        if y.type=='table_close': break
        if y.type=='inline': cells.append(y.content.strip())
    return [any(c!='✅' for c in cells[6::4])] if len(cells)>4 and (len(cells)-4)%4==0 else None
src=open(SDD).read()
def grab(rx):
    m=re.search(rx,src,re.S|re.M); assert m,rx; return m.group(0)
fn=grab(r"^FENCE_AWK=.*?^'\n") if re.search(r"^FENCE_AWK='",src,re.M) else grab(r"^FENCE_AWK=.*?\n(?=\n|[a-z#])")
fn+='\n'+grab(r"^docs_checklist_rows\(\) \{.*?^\}\n")
D=tempfile.mkdtemp(prefix='fz-',dir=os.path.dirname(os.path.abspath(__file__)))
open(D+'/fn.sh','w').write(fn)
docs=[]; tried=0
while len(docs)<N and tried<N*30:
    tried+=1; t,p,m=doc(); o=oracle(t,m)
    if o is None: continue
    docs.append((t,o[0],m))
for i,(t,_,_) in enumerate(docs): open(f'{D}/{i}.md','w').write(t)
K=6
def run(k):
    s=f'. {D}/fn.sh; for ((i={k};i<{len(docs)};i+={K})); do o="$(docs_checklist_rows {D}/$i.md 2>&1)"; printf "%s\\x01%s\\x00" "$i" "$o"; done'
    return subprocess.run(['nice','bash','-c',s],capture_output=True).stdout.decode()
res={}
with ThreadPoolExecutor(K) as e:
    for o in e.map(run,range(K)):
        for r in o.split('\0'):
            if r: a,b=r.split('\1',1); res[int(a)]=b
cnt=collections.Counter(); bad=[]; strict=[]
for i,(t,p,m) in enumerate(docs):
    o=res[i]; nm=sum(1 for l in t.split('\n') if M in l); mode='marcada' if m else 'legada'
    if p or (nm>1): 
        why='pendente' if p else 'marca repetida'
        if o.strip()=='' : cnt[(mode,why,'PASSOU (fail-open)')]+=1; bad.append((len(t),i,mode,why))
        else: cnt[(mode,why,'recusou')]+=1
    else:
        if o.strip()=='': cnt[(mode,'completa','passou')]+=1
        else: cnt[(mode,'completa','recusou a toa '+o.split('|')[0])]+=1; strict.append((len(t),i,mode,o[:60]))
print(len(docs),'documentos de',tried,'gerados')
for k,v in sorted(cnt.items()): print('  ',*k,v,sep=' | ')
for tag,l in(('FAIL-OPEN',bad),('RECUSA A TOA',strict)):
    for x in sorted(l)[:3]: print('-----',tag,x[2:],D+f'/{x[1]}.md'); print(open(f'{D}/{x[1]}.md').read())
