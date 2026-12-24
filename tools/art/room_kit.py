# Tiny room builder on top of Blender. Coordinates are the game's: x right, y up, z toward the camera.
import bpy, bmesh, math, random, sys, os
from mathutils import Matrix, Vector, Euler
CAMS=[Vector((0,-3.05,1.62)),Vector((-.25,-3.9,1.75)),Vector((-.1,-4.5,1.95)),Vector((-.35,-4.7,1.75)),Vector((0,-2,1.6)),Vector((-1.2,-4.2,2.2)),Vector((1.2,-4.2,2.2))]
mats={}
def lin(c):
    c=c.lstrip('#'); v=[int(c[i:i+2],16)/255 for i in (0,2,4)]
    return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in v]
def mat(c,glow=0.):
    k=(c,glow)
    if k in mats: return mats[k]
    m=bpy.data.materials.new(str(k)); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear()
    o=nt.nodes.new('ShaderNodeOutputMaterial')
    if glow:
        b=nt.nodes.new('ShaderNodeEmission'); b.inputs[0].default_value=(*lin(c),1); b.inputs[1].default_value=glow
    else:
        b=nt.nodes.new('ShaderNodeBsdfDiffuse'); b.inputs[0].default_value=(*lin(c),1)
    nt.links.new(b.outputs[0],o.inputs[0]); mats[k]=m; return m
class R:
    def __init__(s):
        bpy.ops.wm.read_factory_settings(use_empty=True); mats.clear()
        s.room=[]; s.panel=[]; s.to=s.room; random.seed(5)
    def _put(s,ob,pos,rot=(0,0,0),c='ffffff',glow=0.,smooth=False):
        # game axes -> blender axes: (x,y,z)->(x,-z,y)
        G=Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
        rm=(Matrix.Rotation(math.radians(rot[1]),4,'Y')@Matrix.Rotation(math.radians(rot[0]),4,'X')@Matrix.Rotation(math.radians(rot[2]),4,'Z'))
        M=G@Matrix.Translation(pos)@rm
        ob.data.transform(M@s._pre if s._pre else M); s._pre=None
        if c is not None:
            ob.data.materials.clear(); ob.data.materials.append(mat(c,glow))
        if smooth:
            for p in ob.data.polygons: p.use_smooth=True
        s.to.append(ob); return ob
    _pre=None
    def _mesh(s,bm):
        me=bpy.data.meshes.new('m'); bm.to_mesh(me); bm.free(); ob=bpy.data.objects.new('m',me); bpy.context.scene.collection.objects.link(ob); return ob
    def box(s,size,pos,c,rot=(0,0,0),bev=.02,glow=0.):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); bmesh.ops.scale(bm,vec=size,verts=bm.verts)
        b=min(bev,min(size)*.45)
        if b>.003: bmesh.ops.bevel(bm,geom=bm.edges[:],offset=b,segments=2,affect='EDGES',profile=.6)
        return s._put(s._mesh(bm),pos,rot,c,glow)
    def ball(s,r,pos,c,scl=(1,1,1),rot=(0,0,0),glow=0.,seg=16):
        bm=bmesh.new(); bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=max(6,seg*5//8),radius=r); bmesh.ops.scale(bm,vec=(scl[0],scl[2],scl[1]),verts=bm.verts)
        bmesh.ops.rotate(bm,verts=bm.verts,matrix=Matrix.Rotation(-math.pi/2,3,'X'))
        return s._put(s._mesh(bm),pos,rot,c,glow,True)
    def cyl(s,r1,r2,h,pos,c,rot=(0,0,0),seg=18,glow=0.):   # r1 top, r2 bottom
        bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=seg,radius1=max(r2,.0001),radius2=max(r1,.0001),depth=h)
        bmesh.ops.rotate(bm,verts=bm.verts,matrix=Matrix.Rotation(-math.pi/2,3,'X'))
        o=s._put(s._mesh(bm),pos,rot,c,glow)
        for p in o.data.polygons: p.use_smooth=len(p.vertices)==4
        return o
    def torus(s,R_,r,pos,c,rot=(0,0,0),glow=0.,seg=24,arc=360):
        bm=bmesh.new(); n=8; rings=[]; m=seg if arc==360 else seg+1
        for i in range(m):
            a=math.radians(arc)*i/seg
            rings.append([bm.verts.new(((R_+r*math.cos(b))*math.cos(a),(R_+r*math.cos(b))*math.sin(a),r*math.sin(b))) for b in [2*math.pi*j/n for j in range(n)]])
        for i in range(seg):
            A=rings[i]; B=rings[(i+1)%m]
            for j in range(n): bm.faces.new((A[j],B[j],B[(j+1)%n],A[(j+1)%n]))
        return s._put(s._mesh(bm),pos,rot,c,glow,True)   # lies in the xy plane, faces the camera
    def grid(s,x0,x1,y0,y1,nx,ny,fn,at,rot=(0,0,0),hole=None,glow=0.):
        # flat patterned sheet in its own xy plane, fn(i,j,x,y)->colour
        bm=bmesh.new(); vs={}
        def v(i,j):
            if (i,j) not in vs: vs[i,j]=bm.verts.new((x0+(x1-x0)*i/nx,y0+(y1-y0)*j/ny,0))
            return vs[i,j]
        cols=[]
        for i in range(nx):
            for j in range(ny):
                x=x0+(x1-x0)*(i+.5)/nx; y=y0+(y1-y0)*(j+.5)/ny
                if hole and hole[0]<x<hole[1] and hole[2]<y<hole[3]: continue
                f=bm.faces.new((v(i,j),v(i+1,j),v(i+1,j+1),v(i,j+1))); cols.append(fn(i,j,x,y))
        me=bpy.data.meshes.new('m'); names=sorted(set(cols)); bm.faces.ensure_lookup_table()
        for f,c in zip(bm.faces,cols): f.material_index=names.index(c)
        bm.to_mesh(me); bm.free()
        for c in names: me.materials.append(mat(c,glow))
        ob=bpy.data.objects.new('m',me); bpy.context.scene.collection.objects.link(ob)
        return s._put(ob,at,rot,None)
    def poly(s,pts,z,c,glow=0.,th=.0):   # flat shape facing the camera
        bm=bmesh.new(); f=bm.faces.new([bm.verts.new((x,y,0)) for x,y in pts]); bm.normal_update()
        if f.normal.z<0: f.normal_flip()
        if th:
            r=bmesh.ops.extrude_face_region(bm,geom=[f]); vv=[e for e in r['geom'] if isinstance(e,bmesh.types.BMVert)]; bmesh.ops.translate(bm,verts=vv,vec=(0,0,th)); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        bmesh.ops.triangulate(bm,faces=bm.faces)
        return s._put(s._mesh(bm),(0,0,z),(0,0,0),c,glow)
    def text(s,t,size,pos,c,rot=(0,0,0),glow=0.,font=None):
        cu=bpy.data.curves.new('t','FONT'); cu.body=t; cu.size=size; cu.align_x='CENTER'; cu.align_y='CENTER'; cu.extrude=.004; cu.offset=size*.022; cu.resolution_u=2
        o=bpy.data.objects.new('t',cu); bpy.context.scene.collection.objects.link(o)
        dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); bpy.data.objects.remove(o)
        ob=bpy.data.objects.new('t',me); bpy.context.scene.collection.objects.link(ob); return s._put(ob,pos,rot,c,glow)
    # ---- big pieces
    HOLE=(-1,1,0,2.2)
    def walls(s,fn,side=None,nx=52,ny=56,side_x=2.15,top=5.6):
        s.grid(-2.6,2.6,0,top,nx,ny,fn,(0,0,-1.6),hole=s.HOLE)
        g=side or fn
        s.grid(-2.4,2.4,0,top,48,ny,g,(-side_x,0,.8),(0,90,0)); s.grid(-2.4,2.4,0,top,48,ny,g,(side_x,0,.8),(0,-90,0))
    def floor(s,fn,nx=26,nz=24,x=2.6,z0=-1.62,z1=3.2):
        s.grid(-x,x,-z1,-z0,nx,nz,fn,(0,0,0),(-90,0,0))
    def begin_panel(s): s.to=s.panel
    def end_panel(s): s.to=s.room
    def panel_wall(s,fn,nx=20,ny=22): s.grid(-1,1,0,2.2,nx,ny,fn,(0,0,-1.6))
    def skirting(s,c,h=.14):
        for a,b in ((-2.15,-1),(1,2.15)): s.box((b-a,h,.05),((a+b)/2,h/2,-1.58),c)
        for x in (-2.13,2.13): s.box((.05,h,4.8),(x,h/2,.8),c)
        t=s.to; s.to=s.panel; s.box((2,h,.05),(0,h/2,-1.58),c); s.to=t
    def frame(s,x,y,w,h,edge,fill,z=-1.57,rot=0,t=.05):
        s.box((w+2*t,h+2*t,.05),(x,y,z),edge,(0,0,rot),.015); s.box((w,h,.02),(x,y,z+.03),fill,(0,0,rot),.004)
    def plant(s,x,z,h=1.,pot='c9694a',leaf='4f9e57'):
        s.cyl(.2*h,.14*h,.34*h,(x,.17*h,z),pot); s.cyl(.215*h,.215*h,.05*h,(x,.34*h,z),pot)
        for i in range(9):
            a=i*2.4; s.ball(.17*h,(x+math.cos(a)*.15*h,(.55+.09*(i%4))*h,z+math.sin(a)*.12*h),leaf if i%2 else '62b368',(.55,1.5,.4),(math.sin(a)*35,math.degrees(a),math.cos(a)*-35))
    def tree(s,x,z,h=2.5,c='58a85c',c2='6fbd6a'):
        s.cyl(.07*h/2,.1*h/2,h*.55,(x,h*.27,z),'8a5f3c')
        for i,(dx,dy,dz,r) in enumerate(((0,.72,0,.3),(-.2,.6,.05,.22),(.2,.62,.04,.23),(.06,.9,0,.2))): s.ball(r*h,(x+dx*h,dy*h,z+dz*h),c2 if i%2 else c,seg=14)
    def pine(s,x,z,h=3.,c='2f6b4f',snow=None):
        s.cyl(.05*h/2,.07*h/2,h*.3,(x,h*.12,z),'6b4630')
        for i in range(4):
            y=h*(.25+i*.19); r=h*(.24-i*.045); s.cyl(0.001,r,h*.3,(x,y+h*.1,z),c,seg=12)
            if snow: s.cyl(0.001,r*.62,h*.19,(x,y+h*.165,z),snow,seg=12)
    def cloud(s,x,y,z,k=1.,c='ffffff'):
        for dx,dy,r in ((0,0,.32),(-.34,-.05,.22),(.36,-.06,.24),(.14,.14,.24)): s.ball(r*k,(x+dx*k,y+dy*k,z),c,(1,.8,.25),glow=.95,seg=14)
    def disc(s,r,pos,c,glow=1.): return s.cyl(r,r,.01,pos,c,(90,0,0),seg=40,glow=glow)
    def sky(s,c,z=-4.6): s.grid(-9,9,-1,9,1,1,lambda *a:c,(0,0,z),glow=1.)
    def bulbs(s,x0,y0,x1,y1,sag,n,cols,z,wire='40303a',r=.045,glow=1.6):
        prev=None
        for i in range(n+1):
            t=i/n; x=x0+(x1-x0)*t; y=y0+(y1-y0)*t-sag*4*t*(1-t)
            if prev:
                d=math.hypot(x-prev[0],y-prev[1]); s.box((d,.014,.014),((x+prev[0])/2,(y+prev[1])/2,z),wire,(0,0,math.degrees(math.atan2(y-prev[1],x-prev[0]))),0)
            if 0<i<n: s.ball(r,(x,y-r*1.2,z),cols[i%len(cols)],(1,1.25,1),glow=glow,seg=8)
            prev=(x,y)
    # ---- light and bake
    def bake(s,name,out,ambient=('fff6ee',.62),sun=('fff1dc',2.0,(-38,24)),res=1024,samples=48,lamps=()):
        sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=samples; sc.cycles.use_denoising=False; sc.cycles.max_bounces=3; sc.cycles.diffuse_bounces=3; sc.render.threads_mode='AUTO'
        w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=w.node_tree.nodes['Background']; bg.inputs[0].default_value=(*lin(ambient[0]),1); bg.inputs[1].default_value=ambient[1]
        if sun:
            l=bpy.data.lights.new('s','SUN'); l.color=lin(sun[0]); l.energy=sun[1]; l.angle=.5; o=bpy.data.objects.new('s',l); sc.collection.objects.link(o)
            o.rotation_euler=Euler((math.radians(90+sun[2][0]-0),0,math.radians(sun[2][1])),'XYZ')
        for p,c,e,r in lamps:
            l=bpy.data.lights.new('p','POINT'); l.color=lin(c); l.energy=e; l.shadow_soft_size=r; o=bpy.data.objects.new('p',l); sc.collection.objects.link(o); o.location=(p[0],-p[2],p[1])
        def join(lst,nm):
            bpy.ops.object.select_all(action='DESELECT')
            for o in lst: o.select_set(True)
            bpy.context.view_layer.objects.active=lst[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=nm; o.data.name=nm; return o
        obs=[join(s.room,'room'),join(s.panel,'wall_break')]
        img=bpy.data.images.new(name,res,res,float_buffer=True); img.colorspace_settings.name='Linear Rec.709' if 'Linear Rec.709' in [i.name for i in bpy.types.ColorManagedInputColorspaceSettings.bl_rna.properties['name'].enum_items] else 'Non-Color'
        for o in obs:
            me=o.data; hid=[]
            for p in me.polygons:
                vis=any((c-p.center).dot(p.normal)>0.01 for c in CAMS); hid.append(not vis)
            at=me.attributes.new('hid','BOOLEAN','FACE'); at.data.foreach_set('value',hid)
            me.uv_layers.new(name='UVMap')
            for m in me.materials:
                n=m.node_tree.nodes.get('BK') or m.node_tree.nodes.new('ShaderNodeTexImage'); n.name='BK'; n.image=img; m.node_tree.nodes.active=n
        bpy.ops.object.select_all(action='DESELECT')
        for o in obs: o.select_set(True)
        bpy.context.view_layer.objects.active=obs[0]
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE')
        for o in obs:
            bm=bmesh.from_edit_mesh(o.data); L=bm.faces.layers.bool.get('hid') or bm.faces.layers.bool['hid']
            for f in bm.faces: f.select=not f[L]
            bmesh.update_edit_mesh(o.data)
        bpy.ops.uv.smart_project(angle_limit=math.radians(78),island_margin=0,area_weight=0,correct_aspect=True,scale_to_bounds=False)
        for o in obs:   # little things get more pixels, far and high things fewer
            bm=bmesh.from_edit_mesh(o.data); uv=bm.loops.layers.uv.active; L=bm.faces.layers.bool['hid']; seen=set()
            for f0 in bm.faces:
                if f0[L] or f0.index in seen: continue
                isl=[f0]; seen.add(f0.index); st=[f0]
                while st:
                    f=st.pop()
                    for l in f.loops:
                        l2=l.link_loop_radial_next
                        if l2 is l: continue
                        g=l2.face
                        if g[L] or g.index in seen: continue
                        if (l[uv].uv-l2.link_loop_next[uv].uv).length<1e-5 and (l.link_loop_next[uv].uv-l2[uv].uv).length<1e-5: seen.add(g.index); isl.append(g); st.append(g)
                ar=sum(f.calc_area() for f in isl); c=sum((f.calc_center_median() for f in isl),Vector())/len(isl)
                k=1.6 if ar<.12 else (1.25 if ar<.6 else 1.)
                if c.z>3.2: k*=.6
                if abs(c.x)>2.05: k*=.5
                if c.y>2.5: k*=.6          # far backdrop
                for f in isl:
                    for l in f.loops: l[uv].uv*=k
            bmesh.update_edit_mesh(o.data)
        bpy.ops.uv.pack_islands(margin=.004,rotate=True,scale=True,margin_method='FRACTION')
        for o in obs:
            bm=bmesh.from_edit_mesh(o.data); uv=bm.loops.layers.uv.active; L=bm.faces.layers.bool['hid']
            for f in bm.faces:
                if f[L]:
                    for l in f.loops: l[uv].uv=(-1,-1)
            bmesh.update_edit_mesh(o.data)
        bpy.ops.object.mode_set(mode='OBJECT')
        sc.render.bake.margin=6; sc.render.bake.use_clear=True
        for i,o in enumerate(obs):
            bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
            sc.render.bake.use_clear=(i==0); bpy.ops.object.bake(type='COMBINED',use_clear=(i==0),margin=6)
        import numpy as np, cv2
        a=np.empty(res*res*4,dtype=np.float32); img.pixels.foreach_get(a); a=a.reshape(res,res,4)[::-1,:,:3]
        a=np.clip(a,0,1); a=np.where(a<=.0031308,a*12.92,1.055*np.power(np.maximum(a,1e-6),1/2.4)-.055)
        im=(np.clip(a,0,1)*255+.5).astype(np.uint8)[:,:,::-1].copy()
        im=cv2.fastNlMeansDenoisingColored(im,None,4,7,5,15)
        os.makedirs(out,exist_ok=True); tex=f'{out}/room_{name}_tex.jpg'; cv2.imwrite(tex,im,[cv2.IMWRITE_JPEG_QUALITY,93])
        # final meshes: only what the camera can see, one material, one texture
        m=bpy.data.materials.new(f'room_{name}'); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(tex); nt.links.new(t.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=1
        tris=0
        for o in obs:
            me=o.data; bm=bmesh.new(); bm.from_mesh(me); L=bm.faces.layers.bool['hid']
            bmesh.ops.delete(bm,geom=[f for f in bm.faces if f[L]],context='FACES')
            for f in bm.faces: f.material_index=0
            bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5)
            bmesh.ops.dissolve_limit(bm,angle_limit=.01,use_dissolve_boundaries=False,verts=bm.verts,edges=bm.edges,delimit={'UV'})
            bmesh.ops.triangulate(bm,faces=bm.faces); tris+=len(bm.faces)
            bm.to_mesh(me); bm.free(); me.materials.clear(); me.materials.append(m); me.attributes.remove(me.attributes['hid'])
            if 'wall' in o.name:
                me.transform(Matrix.Translation((0,-1.6,0)))   # panel origin: bottom middle
        bpy.ops.object.select_all(action='DESELECT')
        for o in obs: o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=f'{out}/room_{name}.glb',use_selection=True,export_format='GLB',export_normals=False,export_image_format='JPEG',export_jpeg_quality=92,export_animations=False)
        print('BAKED',name,'tris',tris,'glb',os.path.getsize(f'{out}/room_{name}.glb')//1024,'KB',flush=True)
