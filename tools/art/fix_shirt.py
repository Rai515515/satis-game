# Re-attaches his shirt to the right bones, straight inside guy.glb (nothing else in the file changes).
import json,struct,sys,numpy as np
src,dst=sys.argv[1:3]
b=bytearray(open(src,'rb').read()); jl=struct.unpack('<I',b[12:16])[0]; J=json.loads(b[20:20+jl]); off=20+jl+8
def acc(i):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; t={5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']]; n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
    o=off+v.get('byteOffset',0)+a.get('byteOffset',0); return np.frombuffer(b,t,a['count']*n,o).reshape(-1,n)
def norm(i,x): return x.astype('f4')/{'u1':255,'u2':65535}.get(x.dtype.str[1:],1)
node=[n for n in J['nodes'] if n.get('name')=='guy' and 'mesh' in n][0]
P=J['meshes'][node['mesh']]['primitives'][0]; A=P['attributes']
names=[J['nodes'][j]['name'] for j in J['skins'][node['skin']]['joints']]; idx={n:i for i,n in enumerate(names)}
pos=acc(A['POSITION']); ji=acc(A['JOINTS_0']); wi=acc(A['WEIGHTS_0']); F=acc(P['indices']).reshape(-1,3)
N=len(pos); W=np.zeros((N,len(names)),'f4'); w=norm(0,wi)
for k in range(4): np.add.at(W,(np.arange(N),ji[:,k].astype(int)),w[:,k])
W0=W.copy()
ss=lambda a,c,x: (lambda t:t*t*(3-2*t))(np.clip((x-a)/(c-a),0,1))
x,y,z=pos.T; ax=np.abs(x)
S=np.array([.24,1.38]);E=np.array([.37,1.11]);d=(E-S);L=np.linalg.norm(d);d/=L
rel=np.stack([ax,y],1)-S; t=rel@d/L; perp=rel@np.array([-d[1],d[0]])   # outward positive
xb=np.interp(y,[1.17,1.46],[.275,.17]); arm=ss(xb-.05,xb+.05,ax)          # the seam runs from armpit to neck
arm=np.where((y<1.185)&(ax<.292),0,arm); arm=np.where((y<1.185)&(ax>=.292),1,arm)
body=[idx[n] for n in ('hips','chest','neck','upper_arm_l','upper_arm_r','forearm_l','forearm_r')]
reg=(y>.93)&(y<1.52)&(W[:,body].sum(1)>.97)&~((ax>.292)&(y<1.12))
for s,sg in (('l',-1),('r',1)):
    m=reg&(x*sg>=0); u,f=idx['upper_arm_'+s],idx['forearm_'+s]; o='r' if s=='l' else 'l'
    fr=W0[:,f]/np.maximum(W0[:,f]+W0[:,u],1e-6)*ss(.75,1.0,t)
    neck=np.minimum(W0[:,idx['neck']]/np.maximum(W0[:,[idx['neck'],idx['chest'],idx['hips']]].sum(1),1e-6),1)*ss(1.36,1.46,y)
    hip=1-ss(.95,1.2,y)
    new=np.zeros_like(W); new[:,u]=arm*(1-fr); new[:,f]=arm*fr; new[:,idx['neck']]=(1-arm)*neck; new[:,idx['hips']]=(1-arm)*(1-neck)*hip; new[:,idx['chest']]=(1-arm)*(1-neck)*(1-hip)
    W[m]=new[m]
# soften the borders a little, over welded points
key=np.round(pos*4000).astype(int); _,inv=np.unique(key,axis=0,return_inverse=True); inv=inv.ravel(); M=inv.max()+1
def weld(V): r=np.zeros((M,V.shape[1]),'f4'); c=np.bincount(inv,minlength=M); np.add.at(r,inv,V); return r/c[:,None]
G=weld(W); e=np.concatenate([inv[F[:,[0,1]]],inv[F[:,[1,2]]],inv[F[:,[2,0]]]]); e=np.unique(np.sort(e,1),axis=0)
rg=weld(reg[:,None].astype('f4'))[:,0]>.5
for it in range(int(sys.argv[3]) if len(sys.argv)>3 else 3):
    a=np.zeros_like(G); c=np.zeros(M); np.add.at(a,e[:,0],G[e[:,1]]); np.add.at(a,e[:,1],G[e[:,0]]); np.add.at(c,e[:,0],1); np.add.at(c,e[:,1],1)
    G[rg]=.5*G[rg]+.5*(a/np.maximum(c,1)[:,None])[rg]
W[reg]=G[inv][reg]
T=(y>.75)&(y<1.185)&(ax<.292); A2=[idx[n+q] for n in ('upper_arm_','forearm_','hand_') for q in 'lr']      # nothing on the trunk follows an arm
lost=W[:,A2].sum(1)*T; h2=1-ss(.95,1.2,y)
for q in A2: W[T,q]=0
W[:,idx['hips']]+=lost*h2; W[:,idx['chest']]+=lost*(1-h2)
o4=np.argsort(-W,1)[:,:4]; w4=np.take_along_axis(W,o4,1); w4/=w4.sum(1,keepdims=True)
def put(i,arr):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; o=off+v.get('byteOffset',0)+a.get('byteOffset',0); b[o:o+arr.nbytes]=arr.tobytes()
wt=wi.dtype
if wt.kind=='u':
    mx=np.iinfo(wt).max; q=np.floor(w4*mx).astype('i8'); q[:,0]+=mx-q.sum(1); w4=q.astype(wt)
put(A['JOINTS_0'],np.where(np.asarray(w4)>0,o4,0).astype(ji.dtype)); put(A['WEIGHTS_0'],w4.astype(wt))
open(dst,'wb').write(b); print('moved',int(reg.sum()),'points; stride ok:',all('byteStride' not in J['bufferViews'][J['accessors'][A[k]]['bufferView']] for k in ('JOINTS_0','WEIGHTS_0')))
