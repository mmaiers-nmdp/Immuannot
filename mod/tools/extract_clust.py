import sys

buf = []
source = []

for line in sys.stdin:
    if not line: break
    if line[0] == '>' :
        if len(buf) > 0 :
            source = sorted(source)
            print(','.join(buf), source[0], ','.join(source), sep='\t')
        buf = []
        source = []
    else :
        llst = line.split()
        gene = llst[2][1:].split('*')[0]
        source.append(llst[2][1:-3])
        if gene not in buf:
            buf.append(gene)

source = sorted(source, key=lambda x: x.count(':'), reverse=True)
print(','.join(buf), source[0], ','.join(source), sep='\t')
