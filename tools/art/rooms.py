import sys, math, random
sys.path.insert(0,__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from room_kit import R
OUT="assets/models"
def pick(*c): return lambda i,j,x,y: c[(i+j)%len(c)]
def planks(a,b,c,d):
    def f(i,j,x,y): return [a,b,c,a,b][(i*7+((j+i*5)//7)*3)%5]
    return f
W='fffaf0'; INK='33202a'; GOLD='ffc93c'

def restaurant(s):
    s.floor(pick('f3e3c8','8e2f3f'),18,17); 
    wall=lambda i,j,x,y: ('6b3a2c' if i%4 else '5a2f24') if y<1.0 else ('a33a4c' if (i//2)%2 else '94303f')
    s.walls(wall); s.box((4.4,.07,.07),(0,1.0,-1.62),'d9a441')
    for x in (-1.6,1.6):
        s.box((.06,.34,.05),(x,2.35,-1.55),'d9a441'); s.cyl(.17,.1,.2,(x,2.6,-1.45),'ffe9b0',glow=1.1)
        s.cyl(.42,.42,.04,(x*1.02,.78,-.75),W); s.cyl(.44,.5,.34,(x*1.02,.62,-.75),W); s.cyl(.05,.05,.6,(x*1.02,.3,-.75),'5a2f24'); s.cyl(.22,.25,.04,(x*1.02,.02,-.75),'5a2f24')
        s.cyl(.03,.035,.26,(x*1.02,.93,-.75),W); s.ball(.035,(x*1.02,1.1,-.75),'ffb638',(1,1.7,1),glow=2)
        s.cyl(.14,.12,.02,(x*.92,.81,-.6),W); s.cyl(.05,.02,.14,(x*1.13,.9,-.62),'d8f0ff'); 
    s.frame(-1.55,3.15,.6,.5,'d9a441','f3d7a0'); s.ball(.14,(-1.55,3.15,-1.53),'e2574c',(1,1,.2)); s.frame(1.5,3.2,.5,.62,'d9a441','4f7a6b'); s.cyl(.05,.09,.3,(1.5,3.15,-1.53),'dff0d8',(0,0,0))
    # wine rack above
    s.box((2.1,.06,.24),(0,2.75,-1.48),'5a2f24'); 
    for i in range(9):
        c=['3f7a4f','7a2f3f','c9a13f'][i%3]; x=-.88+i*.22; s.cyl(.055,.055,.22,(x,2.9,-1.46),c,seg=12); s.cyl(.02,.03,.12,(x,3.07,-1.46),c,seg=10)
    s.bulbs(-2.1,4.3,2.1,4.3,.5,14,['ffe9a8'],-1.2)
    s.begin_panel(); s.panel_wall(wall); s.frame(0,1.55,1.16,.86,'c98a4a','2d3b36')
    s.text('TODAY\'S SPECIAL',.115,(0,1.83,-1.53),'ffe9a8'); s.text('PAY THE BILL',.15,(0,1.6,-1.53),W); s.text('(YOU. NOT HER.)',.1,(0,1.38,-1.53),'ff9e9e'); s.box((2,.07,.07),(0,1.0,-1.6),'d9a441'); s.end_panel(); s.skirting('4a261d')
    return dict(ambient=('fff0e4',.85),sun=('fff0d8',1.6,(-42,20)),lamps=[((-1.6,2.6,-1.1),'ffcf86',14,.2),((1.6,2.6,-1.1),'ffcf86',14,.2)])

def gym(s):
    s.floor(lambda i,j,x,y:['3d4356','454b60','3d4356','4c5470'][(i*13+j*7)%4],20,19)
    wall=lambda i,j,x,y:'ffd23f' if 1.1<y<1.4 else ('5f7ba6' if y<1.2 else '86a2c9')
    s.walls(wall)
    s.box((.9,.06,.4),(1.75,.45,-1.25),'33384a'); s.box((.9,.06,.4),(1.75,.95,-1.3),'33384a')
    for x in (1.35,2.12): s.box((.06,1.1,.36),(x,.55,-1.28),'2a2e3d')
    for j,y in enumerate((.58,1.08)):
        for i in range(3):
            x=1.48+i*.25
            for d in (-.07,.07): s.cyl(.09,.09,.06,(x+d,y,-1.2),['e5383b','22b5a5','8d6bff'][(i+j)%3],(0,0,90))
            s.cyl(.025,.025,.2,(x,y,-1.2),'c9d3e3',(0,0,90))
    s.cyl(.2,.22,1.05,(-1.62,1.75,-1.0),'d8353c'); s.cyl(.205,.205,.1,(-1.62,1.75,-1.0),W); s.ball(.2,(-1.62,2.27,-1.0),'d8353c',(1,.3,1))
    for d in (-.1,.1): s.box((.02,2.0,.02),(-1.62+d,3.3,-1.0),'9aa3b5',(0,0,d*30))
    s.box((.5,.12,1.1),(-1.75,.42,-.5),'e5383b'); s.box((.1,.36,.1),(-1.75,.2,-.9),'2a2e3d'); s.box((.1,.36,.1),(-1.75,.2,-.1),'2a2e3d')
    s.frame(-1.5,2.95,.62,.8,'2a2e3d','ffd23f'); s.text('NO',.24,(-1.5,3.15,-1.53),INK); s.text('EXCUSES',.125,(-1.5,2.85,-1.53),INK)
    s.frame(1.5,2.6,.6,.8,'2a2e3d','f2f5fa'); s.ball(.13,(1.5,2.82,-1.54),'e2a37c',(1,1,.2)); s.ball(.22,(1.5,2.5,-1.54),'e5383b',(1,.8,.15)); s.ball(.1,(1.24,2.62,-1.53),'e2a37c',(1,1,.3)); s.ball(.1,(1.76,2.62,-1.53),'e2a37c',(1,1,.3))
    s.begin_panel(); s.panel_wall(wall); s.box((1.6,1.75,.03),(0,1.1,-1.58),'2a2e3d'); s.box((1.5,1.65,.03),(0,1.1,-1.565),'cfe4f5')
    for x in (-.45,.1,.5): s.poly([(x-.12,.35),(x-.02,.35),(x+.3,1.85),(x+.2,1.85)],-1.545,'e6f3fd')
    s.text('LIFT MORE',.17,(0,1.62,-1.54),'e5383b'); s.text('TALK LESS',.17,(0,1.4,-1.54),INK); s.end_panel(); s.skirting('2a2e3d')
    return dict(ambient=('eef4ff',.72))

def road(s):
    sky='a9dcf5'; s.sky(sky)
    s.floor(lambda i,j,x,y:'5a5f6e' if abs(x)<1.5 else 'd9b777',52,30,x=5,z0=-4.6)
    for i in range(6): s.box((.12,.012,.62),(-1.32,.006,-3.2+i*1.2),W,bev=0); s.box((.12,.012,.62),(1.32,.006,-3.2+i*1.2),W,bev=0)
    for x,r,c in ((-3.2,1.7,'7cbf6e'),(-1.0,1.35,'8fcf7d'),(1.4,1.6,'74b567'),(3.6,1.9,'8fcf7d')): s.ball(r,(x,-.1,-4.2),c,(1.5,1,.25))
    s.cloud(-1.7,4.1,-4.2,.9); s.cloud(1.5,4.7,-4.2,.7); s.cloud(2.9,3.6,-4.2,.8); s.disc(.42,(1.7,3.75,-4.45),'ffdc5e')
    # broken down car
    x=-1.95; s.box((1.1,.46,1.3),(x,.5,-1.05),'2fb3a3',bev=.12); s.box((.92,.4,.8),(x,.88,-1.2),'cfeefa',bev=.12); s.box((.98,.07,.8),(x,1.1,-1.2),'2fb3a3',bev=.03)
    for z in (-.55,-1.5): s.cyl(.22,.22,.18,(x+.5,.22,z),'2c2a33',(0,0,90)); s.cyl(.1,.1,.2,(x+.5,.22,z),'c9d3e3',(0,0,90))
    s.ball(.08,(x+.3,.55,-.38),'fff6c0',(1,1,.5),glow=1.2); s.box((.8,.03,.5),(x,.95,-.52),'2fb3a3',(-48,0,0))
    for i,(dx,dy,r) in enumerate(((0,1.35,.13),(.12,1.6,.17),(-.06,1.88,.2),(.1,2.2,.15))): s.ball(r,(x+.2+dx,dy,-.6),'e9eef5')
    # sign post that points everywhere
    s.cyl(.045,.05,2.9,(1.62,1.45,-1.35),'c9ccd6')
    for y,t,c,d in ((2.75,'HERE',"3f8cff",1),(2.42,'THERE','e5383b',-1),(2.09,'NOWHERE','2f9e6a',1)):
        w=.42; pts=[(-w,-.12),(w-.1,-.12),(w+.05,0),(w-.1,.12),(-w,.12)]; s.poly([(1.6+d*p[0],y+p[1]) for p in pts],-1.3,c,th=.03); s.text(t,.13,(1.6-.03*d,y,-1.26),W)
    s.box((.34,.5,.16),(1.72,.25,-.7),W,bev=.06); s.box((.345,.2,.165),(1.72,.42,-.7),GOLD,bev=.06); s.text('0 KM',.1,(1.72,.2,-.61),INK)
    for x in (-1.15,1.15): s.box((.09,2.6,.09),(x,1.3,-1.68),'8a6a4a')
    s.box((2.6,.1,.12),(0,2.29,-1.66),'8a6a4a'); s.text('WELCOME BACK. AGAIN.',.17,(0,2.5,-1.64),'2f4a3a')
    s.begin_panel(); s.box((2.0,2.05,.08),(0,1.12,-1.62),'fff3d6'); s.box((1.86,1.9,.03),(0,1.12,-1.575),'ff8fa8'); s.poly([(-.6,.55),(.1,.55),(.1,.3),(.62,.75),(.1,1.2),(.1,.95),(-.6,.95)],-1.55,W,th=.02); s.text('SHORTCUT',.27,(0,1.7,-1.54),INK); s.text('(TRUST ME)',.15,(0,1.42,-1.54),W); s.end_panel()
    return dict(ambient=('eaf6ff',.62),sun=('fff3d6',2.5,(-40,-26)))

def beach(s):
    s.sky('9fe0f7'); s.floor(lambda i,j,x,y:['f4dca0','f0d592','f7e2ae'][(i*5+j*11)%3],40,40,x=6,z0=-2.7)
    s.box((14,.1,1.6),(0,.02,-3.5),'39b6d8',bev=.02); s.box((14,.12,.18),(0,.03,-2.75),W,bev=.05); s.box((14,.12,.1),(0,.06,-3.3),'7fd6ec',bev=.04); s.box((14,.5,.1),(0,.3,-4.4),'2a9fc6')
    s.cloud(-1.8,4.4,-4.3,.9); s.cloud(1.2,4.9,-4.3,.8); s.disc(.45,(-1.5,3.4,-4.45),'ffdf5e')
    for sx,bx in ((1,1.75),(-1,-2.2)):
        for i in range(7): s.cyl(.075-.003*i,.09-.003*i,.46,(bx-sx*.03*i*i*.35,.22+i*.42,-1.6),'a9794a' if i%2 else 'b98a58',(0,0,sx*i*2))
        tx=bx-sx*.38; ty=3.15
        for i in range(8):
            a=i*math.pi/4; s.ball(.62,(tx+math.cos(a)*.5,ty-.05+math.sin(a)*.2-.12,-1.6+math.sin(a)*.4),'3f9e5a' if i%2 else '55b56a',(1,.1,.3),(0,-math.degrees(a),-24))
        for d in (-.1,.08): s.ball(.1,(tx+d,ty-.2,-1.45),'7a4a2a')
    s.cyl(.03,.03,2.1,(-1.5,1.05,-.85),W,(0,0,6)); 
    for i in range(8):
        a=i*math.pi/4; s.poly([(0,0)],0,W) if 0 else None
    s.cyl(.02,.75,.34,(-1.6,2.1,-.85),'ff5f7a',(0,0,6),seg=8); s.cyl(.02,.52,.24,(-1.61,2.2,-.85),W,(0,0,6),seg=8); s.cyl(.02,.3,.15,(-1.62,2.28,-.85),'ff5f7a',(0,0,6),seg=8)
    s.box((.62,.05,1.2),(-1.72,.05,-.35),'4a90e2'); s.box((.14,.055,1.2),(-1.72,.054,-.35),W)
    s.ball(.16,(1.62,.14,-.5),'f4a03a',(1.2,.75,1)); 
    for d in (-1,1): s.ball(.06,(1.62+d*.24,.2,-.4),'f4a03a'); s.ball(.03,(1.62+d*.07,.3,-.38),INK)
    s.box((.35,1.9,.06),(1.75,.95,-1.05),'ffd23f',(0,-12,-7),bev=.17); s.box((.08,1.7,.065),(1.75,.95,-1.045),'ff5f7a',(0,-12,-7),bev=.03)
    s.poly([(-1.25,2.2),(1.25,2.2),(.95,2.75),(-.95,2.75)],-1.62,'2f8fae',th=.2); s.box((1.4,.3,.05),(0,2.45,-1.38),'fff3d6'); s.text('SNACK SHACK',.17,(0,2.45,-1.34),'e5383b')
    s.begin_panel()
    for i in range(10): s.box((.2,2.2,.06),(-.9+i*.2,1.1,-1.61),'ff8a9a' if i%2 else W,bev=.012)
    s.box((1.3,.75,.05),(0,1.3,-1.57),'5a3a2a'); s.box((1.5,.08,.2),(0,.9,-1.5),'c98a55'); s.text('NO PHOTOS',.17,(0,1.45,-1.53),GOLD); s.text('OF HIS THUMB',.13,(0,1.2,-1.53),W); s.end_panel()
    return dict(ambient=('eaf8ff',.6),sun=('fff3d6',2.6,(-40,24)))

def airport(s):
    s.floor(lambda i,j,x,y:['dfe6ee','d5dde8'][(i//2+j//2)%2],26,24)
    wall=lambda i,j,x,y:'c4d2e2' if y<.9 else 'dbe6f1'
    s.walls(wall)
    for x in (-1.6,1.6):
        s.box((1.0,1.9,.05),(x,2.2,-1.57),'6d7f99'); s.box((.9,1.8,.03),(x,2.2,-1.55),'9fdcf7',glow=1.0)
        s.ball(.2,(x+.1,1.5,-1.53),'8fcf7d',(2.0,.6,.05))
    s.box((.6,.14,.03),(-1.62,2.25,-1.52),W,bev=.06); s.poly([(-1.72,2.25),(-1.5,2.25),(-1.38,1.98),(-1.5,1.98)],-1.5,'e5383b'); s.poly([(-1.92,2.3),(-1.8,2.3),(-1.9,2.55),(-1.98,2.55)],-1.5,'e5383b'); s.cloud(1.6,2.65,-1.52,.5)
    for sx in (-1,1):
        for i in range(3):
            z=-1.15+i*.62; s.box((.46,.08,.5),(sx*1.8,.45,z),'3f6fd8',bev=.03); s.box((.08,.5,.5),(sx*2.03,.72,z),'3f6fd8',bev=.03)
        s.box((.08,.4,1.7),(sx*1.85,.2,-.5),'7d8aa0')
    s.box((2.7,.78,.14),(0,2.85,-1.45),'222a3a',bev=.03)
    for j,(a,b,c) in enumerate((('GOA','DELAYED','ff6b5e'),('PARIS','DELAYED','ff6b5e'),('HIS BRAIN','CANCELLED','ffd23f'))):
        y=3.09-j*.235; s.text(a,.13,(-.72,y,-1.36),W,glow=1); s.text(b,.13,(.68,y,-1.36),c,glow=1.0)
    for i in range(2): s.box((.05,1.3,.05),(-1.0+i*2,3.8,-1.45),'7d8aa0')
    s.begin_panel(); s.panel_wall(wall); s.box((1.5,1.95,.05),(0,.98,-1.58),'5a6c88'); 
    for x in (-.36,.36): s.box((.68,1.8,.04),(x,.93,-1.55),'9db4cd'); s.box((.5,.75,.03),(x,1.25,-1.53),'d5f0ff')
    s.box((1.5,.26,.08),(0,2.05,-1.54),'ffc93c'); s.text('GATE 13',.2,(0,2.05,-1.49),INK); s.end_panel(); s.skirting('7d8aa0')
    return dict(ambient=('f2f8ff',.75))

def shelf(s,x,z,cols,rot,n=5,w=1.5,h=2.6):
    # a supermarket shelf along the side
    s.box((.06,h,w),(x+rot*.26,h/2,z),'8b95a8'); random.seed(int(x*10)+3)
    for r in range(4):
        y=.18+r*.62; s.box((.5,.05,w),(x,y,z),'e9edf3'); 
        for i in range(n):
            zz=z-w/2+.16+i*(w-.3)/(n-1); c=cols[(i//2+r)%len(cols)]; t=(i//2+r)%3
            if t==0: s.box((.22,.34,.2),(x-rot*.08,y+.2,zz),c)
            elif t==1: s.cyl(.09,.1,.32,(x-rot*.08,y+.19,zz),c,seg=12); s.cyl(.05,.05,.07,(x-rot*.08,y+.38,zz),W,seg=10)
            else: s.ball(.12,(x-rot*.08,y+.14,zz),c,seg=12)
def supermarket(s):
    s.floor(pick('eef3f0','dfe9e4'),20,18)
    wall=lambda i,j,x,y:'2f9e6a' if 2.3<y<2.45 else 'd9f0df'
    s.walls(wall)
    cols=['e5383b','ffc93c','3f8cff','55b944','ff8ab5','ff9a3d']
    shelf(s,-1.75,-.75,cols,-1); shelf(s,1.75,-.75,cols[::-1],1)
    s.box((2.3,.5,.1),(0,3.0,-1.3),'2f9e6a'); s.text('AISLE 4: ONIONS',.21,(0,3.1,-1.23),W); s.text('AISLE 5: ALSO ONIONS',.12,(0,2.88,-1.23),'d9f0df')
    for x in (-.9,.9): s.box((.025,1.4,.025),(x,3.9,-1.3),'8b95a8')
    s.box((.5,.16,.02),(-1.55,2.95,-1.55),'ff5a5a'); s.text('SALE',.14,(-1.55,2.95,-1.53),W)
    s.begin_panel(); s.panel_wall(wall); s.box((1.9,2.0,.06),(0,1.05,-1.6),'5f7f94'); 
    for k in (-.47,.47):
        s.box((.86,1.55,.03),(k,.93,-1.565),'eaf8ff',glow=.95)
        for r in range(3):
            s.box((.86,.03,.08),(k,.3+r*.5,-1.53),'9fb4c4')
            for i in range(4): s.box((.13,.26,.07),(k-.3+i*.2,.45+r*.5,-1.51),W); s.box((.132,.09,.072),(k-.3+i*.2,.41+r*.5,-1.51),'3f8cff')
    s.box((1.9,.28,.1),(0,1.9,-1.55),'3f8cff'); s.text('MILK. RIGHT HERE.',.17,(0,1.9,-1.49),W); s.end_panel(); s.skirting('8fc7a5')
    return dict(ambient=('f7fff9',.8),sun=('ffffff',1.5,(-45,18)))

def cricket(s):
    s.sky('9ad7f5')
    s.floor(lambda i,j,x,y:'d9bd84' if abs(x)<.95 else ('63b85c' if (j//3)%2 else '56a951'),42,42,x=6,z0=-3.6)
    s.box((1.9,.012,.05),(0,.008,.55),W,bev=0); s.box((1.9,.012,.05),(0,.008,-.75),W,bev=0)
    random.seed(2)
    for r in range(6):
        s.box((12,.34,.3),(0,.5+r*.34,-3.5-r*.16),['5570a6','4c659a'][r%2],bev=.01)
        for i in range(34):
            x=-5.2+i*.31+random.uniform(-.06,.06); s.ball(.1,(x,.78+r*.34,-3.38-r*.16),random.choice(['ffb98a','e2a37c','c98660','8a5a3c']),seg=6); s.ball(.13,(x,.62+r*.34,-3.38-r*.16),random.choice(['e5383b','ffc93c','3f8cff',W,'ff8ab5','55c06a']),(1,.8,.6),seg=6)
    s.box((12,.5,.08),(0,.25,-3.2),'fff3d6'); s.text('DRINK WATER   *   SAY SORRY   *   DRINK WATER',.24,(0,.27,-3.14),'d8353c')
    for sx in (-1,1):
        s.box((.1,4.4,.1),(sx*2.5,2.2,-3.9),'c9d3e3'); s.box((1.0,.62,.1),(sx*2.4,4.5,-3.8),'8b95a8')
        for i in range(8): s.ball(.09,(sx*2.4-.36+(i%4)*.24,4.35+(i//4)*.28,-3.72),'fffbe0',(1,1,.4),glow=1.6,seg=10)
        s.box((.03,1.1,.03),(sx*1.72,.55,-1.2),W); s.poly([(sx*1.72,1.1),(sx*1.72+.36,.98),(sx*1.72,.84)],-1.2,'ff5f7a',th=.01)
    s.cloud(.2,5.2,-4.3,.8); s.cloud(-1.9,5.6,-4.3,.6)
    for x in (-1.08,1.08): s.box((.12,2.55,.12),(x,1.27,-1.68),'41506e')
    s.box((2.35,.42,.12),(0,2.42,-1.66),'e5383b'); s.text('SCOREBOARD',.24,(0,2.42,-1.59),W)
    s.begin_panel(); s.box((2,2.2,.08),(0,1.1,-1.63),'26354f'); 
    for y,a,b,c in ((1.85,'HER','99*','7dff9a'),(1.45,'HIM','0','ff8a7a'),(1.05,'EXCUSES','47','ffd23f')): s.box((1.8,.34,.02),(0,y,-1.58),'1a2538'); s.text(a,.22,(-.38,y,-1.565),W); s.text(b,.24,(.62,y,-1.565),c,glow=1)
    s.box((1.8,.5,.02),(0,.5,-1.58),'fff3d6'); s.text('OUT: LEG BEFORE EGO',.145,(0,.5,-1.565),'d8353c'); s.end_panel()
    return dict(ambient=('eaf6ff',.62),sun=('fff3d6',2.5,(-42,24)))

def wedding(s):
    s.floor(lambda i,j,x,y:'b3224a' if abs(x)<1.25 else 'f2d9b0',42,24)
    for x in (-1.25,1.25): s.box((.07,.014,4.7),(x,.008,.8),GOLD,bev=0)
    wall=lambda i,j,x,y:'ff9fbf' if (i//2)%2 else 'ff8db1'
    s.walls(wall)
    for sx in (-1,1):
        s.cyl(.1,.1,3.3,(sx*1.5,1.65,-1.2),GOLD); s.cyl(.17,.2,.24,(sx*1.5,.12,-1.2),'e09a10'); s.ball(.17,(sx*1.5,3.36,-1.2),GOLD)
        for i in range(12): s.ball(.075,(sx*(1.5+.13*math.cos(i*1.05)),.55+i*.21,-1.2+.13*math.sin(i*1.05)),'ff9a1f' if i%2 else 'ffd23f',seg=10)
        for i in range(5): s.box((.16,2.6,.1),(sx*(1.75+i*.12),2.2,-1.5+i*.03),'e0457a' if i%2 else 'f0608f',(0,0,sx*3),bev=.05)
        s.box((.5,.09,.46),(sx*1.75,.5,-.35),'e0457a',bev=.04); s.box((.5,.62,.08),(sx*1.8,.86,-.62),GOLD,bev=.04)
        for dx in (-.2,.2): s.box((.05,.46,.05),(sx*1.75+dx,.23,-.18),GOLD)
    for k in range(4):
        x0=-1.5+k*.75
        for i in range(9):
            t=i/8; s.ball(.075,(x0+.75*t,3.3-.42*4*t*(1-t),-1.15),'ff9a1f' if i%2 else 'ffd23f',seg=10)
        s.ball(.1,(x0+.375,2.75,-1.15),'e5383b',(1,1.3,1),seg=12)
    s.bulbs(-2.1,4.4,2.1,4.4,.45,16,['fff0b0','ffc0d8'],-1.0)
    s.begin_panel(); s.panel_wall(wall); random.seed(4)
    for i in range(150):
        a=random.uniform(0,2*math.pi); q=math.sqrt(random.random()); x=q*math.cos(a)*.92; y=1.08+q*math.sin(a)*.98; s.ball(random.uniform(.07,.1),(x,y,-1.57),random.choice(['ffffff','ffd9e6','ff6f9c','ffb3cd','f7f0ff']),(1,1,.45),seg=8)
    s.box((1.35,.46,.05),(0,1.62,-1.5),'fff6dc',bev=.1); s.text('SHE SAID',.13,(0,1.72,-1.46),'c2355f'); s.text('"ABSOLUTELY NOT"',.125,(0,1.55,-1.46),'c2355f'); s.end_panel(); s.skirting('e09a10')
    return dict(ambient=('ffeef2',.72),sun=('fff0d8',1.7,(-42,20)))

def office(s):
    s.floor(lambda i,j,x,y:['5f86a8','567c9d','6990b1'][(i+j*2)%3],16,15)
    wall=lambda i,j,x,y:'eef0ea'
    s.walls(wall,nx=26,ny=28)
    s.box((.9,1.3,.05),(-1.62,2.5,-1.57),'c9cfd6'); s.box((.8,1.2,.03),(-1.62,2.5,-1.55),'a9dcf5',glow=1)
    for i,(h,c) in enumerate(((.7,'7d93b5'),(1.0,'93a8c6'),(.55,'6d84a8'),(.85,'8a9fc0'))): s.box((.17,h,.02),(-1.92+i*.2,1.92+h/2,-1.53),c,bev=0)
    s.cyl(.24,.24,.05,(1.55,3.0,-1.55),INK,(90,0,0)); s.cyl(.21,.21,.06,(1.55,3.0,-1.55),W,(90,0,0)); s.box((.02,.15,.02),(1.55,3.06,-1.51),INK); s.box((.11,.02,.02),(1.6,3.0,-1.51),'e5383b')
    for sx in (-1,1):
        s.box((.05,1.15,1.6),(sx*1.32 if 0 else sx*2.05,.6,-.7),'8fa6b8'); s.box((.8,.05,1.2),(sx*1.75,.72,-.7),'e6d2b0'); s.box((.06,.72,.06),(sx*1.42,.36,-.15),'8b95a8'); s.box((.06,.72,.06),(sx*1.42,.36,-1.2),'8b95a8')
        s.box((.05,.42,.62),(sx*1.86,1.06,-.75),INK,(0,sx*8,0)); s.box((.02,.35,.55),(sx*1.82,1.07,-.75),'6fb1ff',(0,sx*8,0),glow=.9); s.box((.12,.12,.12),(sx*1.86,.8,-.75),INK)
        s.box((.18,.03,.45),(sx*1.55,.76,-.75),W); s.cyl(.05,.045,.12,(sx*1.5,.81,-.3),'ff5f7a')
    s.cyl(.16,.16,.4,(1.45,1.32,-1.4),'a5d8f7'); s.box((.36,1.05,.32),(1.45,.55,-1.4),'f2f5f8'); s.box((.1,.06,.06),(1.45,.85,-1.22),'3f8cff')
    s.plant(-1.42,-1.3,.8,'f2f5f8')
    s.begin_panel(); s.panel_wall(wall,4,4); s.box((1.7,1.35,.05),(0,1.35,-1.57),'9aa3b5'); s.box((1.6,1.25,.03),(0,1.35,-1.55),'ffffff')
    s.text('DAYS SINCE LAST',.14,(0,1.8,-1.53),'3a63c9'); s.text('REPLY-ALL:',.17,(0,1.6,-1.53),'3a63c9'); s.text('0',.62,(0,1.14,-1.53),'e5383b'); s.box((1.0,.04,.1),(0,.7,-1.52),'9aa3b5')
    for i,c in enumerate(('ffe45e','ff9ecb','9fe8b0')): s.box((.15,.15,.01),(-.68+i*.18,.95+.04*(i%2),-1.53),c,(0,0,i*8-6),bev=0)
    s.end_panel(); s.skirting('9aa3b5',.1)
    return dict(ambient=('f6fbff',.75),sun=('ffffff',1.7,(-42,20)))

def tent(s,x,z,w,h,a,b,n=8):
    for i in range(n): s.box((w/n,h,.1),(x-w/2+w/n*(i+.5),h/2,z),a if i%2 else b,bev=.02)
    s.poly([(x-w/2-.12,h),(x+w/2+.12,h),(x,h+w*.42)],z-.03,a,th=.12); s.ball(.08,(x,h+w*.44,z),GOLD)
def fair(s):
    s.sky('3d2c6b'); random.seed(3)
    s.floor(lambda i,j,x,y:['b98a6a','ae7f60','c39676'][(i*3+j*5)%3],40,36,x=6,z0=-4.6)
    for i in range(46): s.ball(.022,(random.uniform(-3.4,3.4),random.uniform(2.6,6.4),-4.45),'fff6d0',glow=1.5,seg=6)
    # wheel
    cx,cy=1.55,3.35; s.torus(1.25,.045,(cx,cy,-4.0),'ff7aa8',glow=.8,seg=36); s.torus(.9,.03,(cx,cy,-4.0),'ffd23f',glow=.8,seg=30)
    for i in range(8):
        a=i*math.pi/4; s.box((2.5,.035,.035),(cx,cy,-4.05),'8d7fd0',(0,0,i*22.5),bev=0); x=cx+1.25*math.cos(a); y=cy+1.25*math.sin(a)
        s.box((.26,.2,.2),(x,y-.18,-3.85),['e5383b','3f8cff','ffc93c','55c06a'][i%4],bev=.05); s.ball(.06,(x,y,-3.9),'fff0b0',glow=1.8,seg=8)
    for d in (-.6,.6): s.box((.08,3.6,.08),(cx+d*.75,1.6,-4.1),'8d7fd0',(0,0,d*28))
    tent(s,-2.5,-3.3,2.0,1.9,'e5383b',W); tent(s,2.9,-3.0,1.7,1.5,'22b5a5',W)
    s.bulbs(-2.6,3.6,0,3.2,.35,9,['ffd23f','ff7aa8','7de3ff'],-1.3); s.bulbs(0,3.2,2.6,3.6,.35,9,['ffd23f','ff7aa8','7de3ff'],-1.3)
    # popcorn cart & high barrels
    s.box((.62,.6,.5),(-1.72,.62,-.75),'e5383b'); s.box((.56,.5,.44),(-1.72,1.16,-.75),'fff3c4',glow=.9); s.box((.7,.08,.58),(-1.72,1.46,-.75),'e5383b'); s.text('POP',.2,(-1.72,.64,-.49),W)
    for d in (-.2,.2): s.cyl(.18,.18,.05,(-1.72+d,.2,-.48),GOLD,(90,0,0))
    for i,(x,y) in enumerate(((1.6,.2),(1.95,.2),(1.78,.58))): s.cyl(.17,.17,.36,(x,y,-.8),['3f8cff','ffc93c','ff7aa8'][i]); s.torus(.165,.02,(x,y,-.8),W,(90,0,0))
    s.poly([(-1.3,2.2),(1.3,2.2),(1.02,2.75),(-1.02,2.75)],-1.62,'e5383b',th=.22)
    for i in range(6): s.poly([(-1.3+i*.4333,2.2),(-1.3+(i+.5)*.4333,2.2),(-1.02+(i+.5)*.34,2.75),(-1.02+i*.34,2.75)],-1.39,W,th=.012)
    for i in range(10): s.ball(.05,(-1.18+i*.262,2.17,-1.36),'fff0b0',glow=2.0,seg=8)
    s.begin_panel(); s.box((2,2.2,.06),(0,1.1,-1.64),'5b3fa0'); s.box((2,.7,.14),(0,.35,-1.56),'ffc93c')
    for i in range(5): s.box((.2,.7,.02),(-.8+i*.4,.35,-1.48),'ff7aa8',bev=0)
    for r in range(2):
        s.box((1.8,.05,.14),(0,1.0+r*.48,-1.56),'8a5f3c')
        for i in range(6): c=['ff8ab5','8fd0ff','ffd23f','9fe8b0'][(i+r)%4]; x=-.75+i*.3; s.ball(.09,(x,1.12+r*.48,-1.54),c,seg=10); s.ball(.07,(x,1.25+r*.48,-1.54),c,seg=10); s.ball(.03,(x-.05,1.31+r*.48,-1.54),c,seg=8); s.ball(.03,(x+.05,1.31+r*.48,-1.54),c,seg=8)
    s.box((1.5,.26,.03),(0,1.98,-1.58),'fff3d6'); s.text('100% NOT RIGGED',.145,(0,1.98,-1.56),'e5383b'); s.end_panel()
    return dict(ambient=('b9a8ff',.55),sun=('ffd9b0',1.5,(-38,20)),lamps=[((0,2.9,-.7),'ffcf86',35,.5),((-1.6,1.6,.2),'ff9ecb',12,.3),((1.6,1.6,.2),'8fd0ff',12,.3)])

def clinic(s):
    s.floor(pick('f2fbf8','cfeae3'),20,18)
    wall=lambda i,j,x,y:'8fd4c4' if y<1.1 else 'dff5ee'
    s.walls(wall); s.box((4.4,.06,.05),(0,1.1,-1.62),W)
    s.box((.85,.16,1.7),(-1.8,.62,-.55),W,bev=.06); s.box((.86,.1,1.05),(-1.8,.7,-.25),'7fb8e8',bev=.05); s.box((.6,.14,.36),(-1.8,.76,-1.12),W,bev=.06); s.box((.8,.6,.06),(-1.8,.6,-1.42),'c9d3dc')
    for z in (-1.2,.1): s.box((.06,.55,.06),(-1.45,.28,z),'b4c0cc')
    s.cyl(.02,.02,2.1,(-1.28,1.05,-1.3),'b4c0cc'); s.box((.4,.02,.02),(-1.28,2.1,-1.3),'b4c0cc'); s.box((.18,.3,.06),(-1.42,1.9,-1.3),'bfe8ff',bev=.03); s.text('TEA',.09,(-1.42,1.9,-1.26),'8a4a1c')
    s.box((.8,1.9,.4),(1.78,.95,-1.3),W); 
    for k in (-.19,.19): s.box((.36,1.1,.03),(1.78+k,1.25,-1.09),'d5f0ff')
    for r in range(3):
        for i in range(5): s.cyl(.05,.05,.16,(1.5+i*.14,.86+r*.34,-1.06),['ff9a3d','e5383b','3f8cff',W,'55c06a'][(i+r)%5],seg=10)
    s.box((.8,.42,.03),(1.78,.35,-1.09),'c9ece2')
    s.box((.62,.62,.05),(-1.55,2.95,-1.57),W,bev=.08); s.box((.4,.12,.03),(-1.55,2.95,-1.53),'e5383b'); s.box((.12,.4,.03),(-1.55,2.95,-1.53),'e5383b')
    s.frame(1.5,2.9,.62,.72,'8fd4c4','fff'+'af0'); s.text('MAN FLU',.13,(1.5,3.1,-1.53),'e5383b'); s.text('IS NOT',.11,(1.5,2.9,-1.53),INK); s.text('REAL',.15,(1.5,2.72,-1.53),INK)
    s.begin_panel(); s.panel_wall(wall); s.box((2,.06,.05),(0,1.1,-1.6),W); s.box((1.1,1.6,.04),(0,1.25,-1.58),'9aa3b5'); s.box((1.02,1.52,.03),(0,1.25,-1.56),W)
    s.text('H E',.33,(0,1.76,-1.54),INK); s.text('I S',.27,(0,1.44,-1.54),INK); s.text('F I N E',.2,(0,1.18,-1.54),INK); s.text('stop crying',.13,(0,.95,-1.54),INK); s.box((.7,.02,.01),(0,.8,-1.54),'e5383b',bev=0); s.end_panel(); s.skirting('6fbfae')
    return dict(ambient=('f4fffc',.78),sun=('ffffff',1.6,(-44,20)))

def camp(s):
    s.sky('2a3a6e'); random.seed(8)
    s.floor(lambda i,j,x,y:['4f7f56','4a7850','568860','a98a62','a08058'][((i//3*3+j//3*5)%3) if x*x*.8+y*y>1.5 else 3],132,120,x=6,z0=-4.6)
    for i in range(60): s.ball(.02,(random.uniform(-3.6,3.6),random.uniform(2.4,6.6),-4.5),'fff6d0',glow=1.6,seg=6)
    s.disc(.5,(-1.5,4.3,-4.45),'fdf3cf'); s.disc(.09,(-1.35,4.45,-4.43),'e6d8a8'); s.disc(.06,(-1.68,4.2,-4.43),'e6d8a8')
    for x,r in ((-3,1.5),(0,1.2),(2.8,1.7)): s.ball(r,(x,-.2,-4.3),'2f5560',(1.8,1,.15))
    for x,z,h in ((-2.5,-2.6,3.7),(-1.75,-3.3,3.0),(2.5,-2.5,3.9),(1.6,-3.4,2.9),(3.3,-3.4,3.4),(-3.4,-3.4,3.4),(.4,-3.8,2.8)): s.pine(x,z,h,'2f7a5c' if z>-3 else '27655a')
    for i in range(5): s.cyl(.06,.06,.6,(1.68,.1,-.55),'8a5f3c',(90 if i%2 else 78,i*36,0),seg=10)
    s.ball(.2,(1.68,.32,-.55),'ff8a1f',(.9,1.3,.9),glow=1.7); s.ball(.12,(1.68,.42,-.5),'ffe45e',(.8,1.6,.8),glow=2)
    for i in range(9): s.ball(.09,(1.68+.38*math.cos(i*.7),.05,-.55+.38*math.sin(i*.7)),'8b8f99',seg=8)
    s.cyl(.17,.17,.95,(-1.68,.17,-.6),'9a6b45',(90,16,0)); s.cyl(.13,.13,.96,(-1.68,.17,-.6),'d9b080',(90,16,0))
    s.box((.07,1.2,.07),(-1.45,.6,-1.3),'8a5f3c'); s.box((.78,.42,.05),(-1.5,1.3,-1.25),'d9b080',(0,0,4)); s.text('NO FIRES',.15,(-1.5,1.37,-1.21),'c2262d',(0,0,4)); s.text('(DAVE)',.1,(-1.5,1.21,-1.21),INK,(0,0,4))
    s.poly([(-1.28,0),(-1.0,0),(-1.0,2.2),(-.1,2.2),(-.1,2.62)],-1.7,'e2683c',th=.06); s.poly([(1.28,0),(1.0,0),(1.0,2.2),(.1,2.2),(.1,2.62)],-1.7,'e2683c',th=.06); s.box((.9,.45,.05),(0,2.42,-1.72),'e2683c')
    s.begin_panel()
    s.box((2,2.2,.05),(0,1.1,-1.64),'f2a33c'); 
    for x in (-.8,-.4,.4,.8): s.box((.03,2.2,.02),(x,1.1,-1.6),'d98a28',bev=0)
    s.poly([(-.5,0),(.5,0),(.0,1.75)],-1.6,'4a2c3a',th=.01); s.poly([(-.5,0),(-.62,0),(-.03,1.8),(.0,1.75)],-1.58,'ffd27a',th=.02); s.poly([(.5,0),(.62,0),(.03,1.8),(.0,1.75)],-1.58,'ffd27a',th=.02)
    for x,y,r in ((-.62,1.5,.16),(.6,1.1,.13),(.72,1.75,.1)): s.cyl(r,r,.02,(x,y,-1.6),'5a3428',(90,0,0)); s.cyl(r*.7,r*.7,.022,(x,y,-1.598),'2b1c33',(90,0,0))
    s.end_panel()
    return dict(ambient=('8fa4e6',.62),sun=('b9c8ff',1.3,(-40,-24)),lamps=[((1.5,.7,-.2),'ff9a3d',30,.3),((0,2.2,1.4),'ffd9a0',26,.8)])

def books(s,x0,x1,y,z,h,seed,face=None):
    random.seed(seed); x=x0; cols=['b3383f','2f7d5b','3a63c9','d9a441','7a4fa0','c9694a','2f8f9e','efe3cc']
    while x<x1-.04:
        w=random.uniform(.05,.095); hh=h*random.uniform(.72,.98)
        if face is None: s.box((w*.92,hh,.2),(x+w/2,y+hh/2,z),random.choice(cols),bev=0)
        else: s.box((.2,hh,w*.92),(face,y+hh/2,x+w/2),random.choice(cols),bev=0)
        x+=w
def library(s):
    s.floor(lambda i,j,x,y:['a8713f','9b6537','b57d49'][((i+j)//2*(1 if (i-j)%4<2 else 2)+i)%3],26,24)
    wall=lambda i,j,x,y:'3f6b58'
    s.walls(wall,nx=26,ny=28)
    for sx in (-1,1):
        s.box((1.12,3.5,.06),(sx*1.58,1.75,-1.57),'5c3820')
        for r in range(6): s.box((1.12,.05,.3),(sx*1.58,.1+r*.58,-1.44),'7a4c2c'); books(s,sx*1.58-.5,sx*1.58+.5,.13+r*.58,-1.42,.46,r*7+sx) if r<5 else None
        for d in (-.56,.56): s.box((.06,3.5,.32),(sx*1.58+d,1.75,-1.44),'7a4c2c')
        s.box((1.24,.12,.38),(sx*1.58,3.55,-1.42),'7a4c2c')
        s.box((.06,2.5,1.7),(sx*2.12,1.25,-.35),'5c3820')
        for r in range(4): s.box((.34,.05,1.7),(sx*1.98,.1+r*.62,-.35),'7a4c2c'); books(s,-1.15,.45,.13+r*.62,0,.48,r*5+3*sx+40,sx*1.98) if r<4 else None
    s.box((2.2,.3,.14),(0,2.36,-1.5),'7a4c2c'); s.box((2.0,1.3,.05),(0,3.25,-1.58),'e6d3a8'); s.box((1.9,1.2,.03),(0,3.25,-1.56),'bfe3ea',glow=.9)
    for x in (-.5,0,.5): s.box((.04,1.2,.04),(x,3.25,-1.53),'e6d3a8')
    s.box((1.9,.04,.04),(0,3.25,-1.53),'e6d3a8')
    s.cyl(.02,.02,1.0,(0,4.7,-.6),'d9a441'); s.cyl(.1,.38,.24,(0,4.1,-.6),'2f7d5b')
    s.begin_panel(); s.panel_wall(wall,4,4); s.box((1.6,2.0,.07),(0,1.0,-1.6),'7a4c2c')
    for x in (-.38,.38): s.box((.68,1.8,.04),(x,.95,-1.56),'9a6438',bev=.03); s.box((.48,.5,.03),(x,.45,-1.54),'86542e',bev=.03)
    s.box((1.3,.62,.04),(0,1.4,-1.52),'fff3d6',(0,0,-2),bev=.02); s.text('SILENCE!',.24,(0,1.48,-1.49),'c2262d',(0,0,-2)); s.text('YES, YOU',.14,(0,1.24,-1.49),INK,(0,0,-2)); s.box((2.0,.12,.1),(0,2.12,-1.56),'7a4c2c'); s.end_panel(); s.skirting('5c3820',.1)
    return dict(ambient=('fff0dc',.72),sun=('ffe9c4',1.8,(-40,22)))

def flatpack(s):
    s.floor(planks('d9b48a','cfa87c','e0bd95',0),26,24)
    wall=lambda i,j,x,y:'9fcfe8' if (y>1.9+.35*math.sin(x*3)+.2*math.sin(x*7.3) ) else 'f4ead8'
    s.walls(wall,lambda i,j,x,y:'f4ead8',nx=156,ny=168)
    s.box((1.5,.012,1.9),(-1.5,.008,.2),'e9e5dc',(0,8,0),bev=0)
    def carton(x,y,z,w,h,d,rot=0,t=None):
        s.box((w,h,d),(x,y+h/2,z),'c99a62',(0,rot,0),bev=.012); s.box((w*.2,h+.004,d+.004),(x,y+h/2,z),'e6c795',(0,rot,0),bev=.01)
        if t: s.text(t,.11,(x,y+h*.55,z+d/2+.012),INK,(0,rot,0))
    carton(-1.72,0,-1.0,.8,.62,.6,0,'WARDRÖB'); carton(-1.75,.62,-1.05,.6,.46,.5,0,'SOFÅ?'); carton(1.8,0,-1.15,.7,.5,.5,0,'BITS')
    for i in range(4): s.box((.17,2.3,.04),(1.55+i*.2,1.15,-1.48+i*.02),['e6c795','d9b480'][i%2],(-3,0,-7+i*3),bev=.01)
    s.box((1.0,.05,.26),(1.5,2.72,-1.45),'d9b480',(0,0,-13)); s.box((.05,.3,.2),(1.12,2.66,-1.45),'9aa3b5'); s.ball(.11,(1.8,2.8,-1.4),'ffd23f')
    s.box((.05,1.9,.05),(-1.35,1.0,-1.42),'d9a441',(0,0,-9)); s.box((.05,1.9,.05),(-1.0-.05,1.0,-1.42),'d9a441',(0,0,-9)) if 0 else None
    for d in (-.24,.24): s.box((.05,2.5,.06),(-1.62+d,1.75,-1.45),'d8dde6',(0,0,0)) if 0 else None
    s.cyl(.14,.12,.26,(-1.25,.13,-.2),'c9d3dc'); s.cyl(.125,.125,.02,(-1.25,.255,-.2),'9fcfe8'); s.torus(.14,.012,(-1.25,.3,-.2),'8b95a8')
    s.frame(-1.55,2.75,.6,.5,'d9b480','ffe0ea',rot=14); s.ball(.12,(-1.55,2.75,-1.53),'ff6f9c',(1,1,.2)); s.cyl(.015,.015,1.0,(.0,4.6,-.4),INK); s.ball(.13,(0,4.05,-.4),'fff6d0',glow=1.6)
    s.begin_panel(); s.panel_wall(lambda i,j,x,y:'f4ead8',4,4); s.box((1.3,1.7,.05),(0,1.15,-1.58),'e6c795'); s.box((1.2,1.6,.03),(0,1.15,-1.56),'c79a63')
    for i in range(4): s.box((1.2,.05,.1),(0,.62+i*.38,-1.52),'e6c795',(0,0,[7,-9,5,-14][i]),bev=.01)
    for x,y,c in ((-.3,.78,'e5383b'),(.25,1.12,'3f8cff'),(-.1,1.52,'55c06a')): s.box((.16,.2,.07),(x,y,-1.5),c,(0,0,x*40))
    s.box((.8,.25,.02),(0,2.05,-1.55),'ffffff',(0,0,3),bev=0); s.text('"DONE" -HIM',.12,(0,2.05,-1.53),'3a63c9',(0,0,3)); s.end_panel(); s.skirting(W)
    return dict(ambient=('fff8f0',.75),sun=('fff3d6',1.8,(-42,-22)))

def gaming(s):
    s.floor(lambda i,j,x,y:['2f2750','352c5a','2b2349'][(i*5+j*3)%3],26,24)
    s.cyl(1.0,1.0,.02,(0,.01,.1),'4b2f8f',seg=40); s.cyl(.9,.9,.022,(0,.011,.1),'5d3bb0',seg=40); s.cyl(.55,.55,.024,(0,.012,.1),'4b2f8f',seg=40)
    wall=lambda i,j,x,y:'3c2f6b' if (i//4)%2 else '372a64'
    s.walls(wall)
    for sx,c in ((-1,'ff4fd0'),(1,'2fe3ff')):
        s.box((.05,3.2,.05),(sx*2.08,1.9,-1.55),c,glow=2.6); s.box((.05,.05,4),(sx*2.12,3.5,.6),c,glow=2.4)
        s.box((.95,.06,1.3),(sx*1.75,.76,-.75),'221b3d'); s.box((.06,.76,.06),(sx*1.36,.38,-.2),'221b3d'); s.box((.06,.76,.06),(sx*1.36,.38,-1.3),'221b3d')
        s.box((.7,.46,.05),(sx*1.7,1.16,-1.25),'15102a'); s.box((.63,.39,.03),(sx*1.7,1.16,-1.215),['7dff9a','ff9a5c'][sx>0],glow=1.0); s.box((.1,.2,.05),(sx*1.7,.88,-1.27),'15102a')
        s.box((.4,.03,.14),(sx*1.65,.8,-.85),'15102a'); s.box((.38,.012,.12),(sx*1.65,.815,-.85),c,glow=1.4)
    s.box((.24,.62,.5),(1.98,1.1,-.6),'15102a'); s.torus(.09,.018,(1.85,1.2,-.6),'ff4fd0',(0,-90,0),glow=2)
    for i,(x,y,c) in enumerate(((-1.62,2.35,'ff4fd0'),(-1.36,2.8,'8d6bff'),(-1.88,2.8,'2fe3ff'),(-1.62,3.25,'8d6bff'))): s.cyl(.27,.27,.04,(x,y,-1.57),c,(90,0,0),seg=6,glow=.95)
    s.box((1.0,.05,.24),(1.55,2.35,-1.48),'221b3d')
    for i in range(4): s.box((.16,.2,.12),(1.18+i*.24,2.48,-1.46),['e5383b','ffc93c','55c06a','3f8cff'][i],bev=.03); s.ball(.08,(1.18+i*.24,2.65,-1.46),'ffd9b0',seg=10)
    s.text('HIGH SCORE: MOM',.15,(1.5,3.05,-1.56),'ffd23f',glow=1.4)
    s.box((.4,.05,.4),(-1.45,.04,.35),'d9a06a',(0,20,0)); s.box((.36,.02,.36),(-1.45,.07,.35),'fff0c8',(0,20,0)); s.cyl(.05,.05,.16,(1.5,.08,.3),'1fd655',(90,30,0)); s.cyl(.05,.05,.16,(1.66,.08,.1),'e5383b')
    s.begin_panel(); s.panel_wall(wall); s.box((1.7,1.5,.05),(0,1.3,-1.58),'15102a'); s.box((1.6,1.4,.02),(0,1.3,-1.555),'1c1440')
    s.text('GAME',.42,(0,1.68,-1.53),'ff4f79',glow=1.3); s.text('OVER',.42,(0,1.3,-1.53),'ff4f79',glow=1.3); s.text('INSERT APOLOGY',.13,(0,.88,-1.53),'7dff9a',glow=1.2); s.end_panel(); s.skirting('221b3d',.1)
    return dict(ambient=('d5caff',1.05),sun=('ffe8ff',1.6,(-42,20)),lamps=[((-1.7,2.6,-.7),'ff4fd0',16,.3),((1.7,2.6,-.7),'2fe3ff',16,.3),((0,2.4,1.2),'ffffff',14,.6)])

def dogpark(s):
    s.sky('b5e4f7'); s.floor(lambda i,j,x,y:'ead7ac' if abs(x-.15*math.sin(y*2))<.75 else ['7cc96a','72bf61','86d275'][(i//3*3+j//3*5)%3],132,120,x=6,z0=-4.4)
    for x in range(-7,8): s.ball(.62,(x*.62,.55,-3.7),'4f9e57' if x%2 else '5aab60',(1,1.25,.6),seg=14)
    for x,z,h in ((-2.4,-2.7,3.6),(2.5,-2.9,4.0),(-3.6,-3.3,3.4),(3.9,-3.4,3.4)): s.tree(x,z,h)
    s.cloud(-1.2,4.7,-4.2,.9); s.cloud(1.4,5.2,-4.2,.7)
    for sx in (-1,1):
        for i in range(5): s.box((.13,.85,.05),(sx*(1.2+i*.24),.45,-1.72),W,bev=.02); s.poly([(sx*(1.2+i*.24)-.065,.87),(sx*(1.2+i*.24)+.065,.87),(sx*(1.2+i*.24),.98)],-1.745,W,th=.05)
        s.box((1.2,.07,.04),(sx*1.7,.3,-1.76),W); s.box((1.2,.07,.04),(sx*1.7,.66,-1.76),W)
    s.torus(.42,.05,(-1.72,1.0,-.75),'e5383b'); 
    for i in range(4): s.torus(.42,.054,(-1.72,1.0,-.75),W,(0,0,i*90),arc=40,seg=5)
    for d in (-.46,.46): s.box((.06,1.5,.06),(-1.72+d,.75,-.75),'3f8cff')
    s.cyl(.19,.16,.5,(1.75,.25,-.6),'e5383b'); s.ball(.19,(1.75,.5,-.6),'e5383b'); s.box((.5,.09,.09),(1.75,.42,-.6),'c9d3e3'); s.box((.09,.09,.45),(1.75,.42,-.6),'c9d3e3')
    s.box((.07,1.3,.07),(1.3,.65,-1.35),'8a5f3c'); s.box((.72,.46,.05),(1.42,1.4,-1.3),'3a63c9',bev=.04); s.text('LOST DOG',.12,(1.42,1.5,-1.26),W); s.text('(WRONG ONE)',.085,(1.42,1.35,-1.26),GOLD)
    s.poly([(-1.35,2.05),(1.35,2.05),(0,3.1)],-1.75,'d8353c',th=.3); s.poly([(-.95,2.12),(.95,2.12),(0,2.88)],-1.44,'f7e6c8',th=.01); s.text('NOT YOUR DOG',.145,(0,2.3,-1.42),INK)
    s.ball(.07,(0,2.6,-1.42),INK,(1.2,.9,.3)); 
    for d in (-.09,-.03,.04,.1): s.ball(.032,(d,2.7-.3*abs(d),-1.42),INK,(1,1.2,.3),seg=8)
    s.begin_panel()
    for i in range(10): s.box((2,.22,.06),(0,.11+i*.22,-1.62),'f2cf96' if i%2 else 'eac383',bev=.012)
    s.cyl(.5,.5,.02,(0,1.0,-1.58),'5a3428',(90,0,0),seg=28); s.box((1.0,1.0,.02),(0,.5,-1.58),'5a3428',bev=0); s.torus(.5,.05,(0,1.0,-1.57),W,arc=180,seg=16); 
    for d in (-.5,.5): s.box((.1,1.0,.06),(d,.5,-1.57),W)
    for d in (-.12,.12): s.ball(.06,(d,.95,-1.55),W,(1,1.1,.3),glow=1); s.ball(.03,(d+.01,.94,-1.53),INK,(1,1,.3))
    s.end_panel()
    return dict(ambient=('eef9ff',.62),sun=('fff3d6',2.5,(-42,24)))

def snow(s):
    s.sky('cfe6f7'); s.floor(lambda i,j,x,y:['f7fbff','eef5fc','ffffff'][(i*3+j*5)%3],20,20,x=6,z0=-4.4)
    for x,r,c in ((-2.9,1.7,'e6f0fa'),(0,1.3,'dbe9f7'),(2.9,1.9,'e6f0fa')): s.ball(r,(x,-.2,-4.1),c,(1.6,1,.25))
    for x,z,h in ((-2.45,-2.5,3.8),(-1.7,-3.2,3.0),(2.5,-2.6,4.0),(3.3,-3.3,3.3),(1.75,-3.4,2.8),(-3.4,-3.3,3.4)): s.pine(x,z,h,'3f8a6e','ffffff')
    random.seed(5)
    for i in range(46): s.ball(random.uniform(.02,.045),(random.uniform(-2.6,2.6),random.uniform(1.2,5.5),random.uniform(-2.2,-1.7)),'ffffff',glow=1.1,seg=6)
    for sx,x in ((-1,-1.75),(1,1.8)): s.ball(.62,(x,.05,-.9),'ffffff',(1.1,.55,1)); s.ball(.4,(x+sx*.3,.05,-.3),'f3f9ff',(1.2,.5,1))
    s.ball(.36,(-1.68,.55,-.95),W); s.ball(.27,(-1.68,1.05,-.95),W); s.ball(.2,(-1.68,1.42,-.95),W); s.cyl(.001,.04,.22,(-1.62,1.42,-.7),'ff8a1f',(90,0,0)); s.cyl(.17,.17,.22,(-1.68,1.68,-.95),INK); s.cyl(.26,.26,.03,(-1.68,1.58,-.95),INK)
    for d in (-.07,.07): s.ball(.028,(-1.68+d,1.48,-.77),INK,seg=8)
    for y in (.95,1.12): s.ball(.03,(-1.68,y,-.69),INK,seg=8)
    s.torus(.2,.055,(-1.68,1.24,-.95),'3f8cff',(90,0,0))
    s.box((.6,.05,.95),(1.72,.45,-.6),'c9694a',bev=.02); s.box((.05,.32,1.2),(1.5,.24,-.55),'8a4a2c'); s.box((.05,.32,1.2),(1.94,.24,-.55),'8a4a2c'); s.box((.5,.1,.9),(1.72,.5,-.6),'e5383b',bev=.04)
    s.poly([(-1.45,2.05),(1.45,2.05),(0,3.25)],-1.8,'7a4c2c',th=.3); s.poly([(-1.62,2.0),(-1.42,1.98),(0,3.12),(1.42,1.98),(1.62,2.0),(0,3.5)],-1.82,'ffffff',th=.42); s.box((.9,.3,.05),(0,2.35,-1.47),'e6c795'); s.text('-12° "NOT COLD"',.095,(0,2.35,-1.43),INK)
    for i in range(9): s.cyl(.03,.001,.1+.08*(i%3),(-1.2+i*.3,1.97+(-.05),-1.44),'d9f0ff',seg=8) if i not in (3,4,5) else None
    s.begin_panel()
    for i in range(8): s.cyl(.14,.14,2.0,(0,.14+i*.275,-1.66),'a86f42' if i%2 else '9a6238',(0,0,90),seg=16)
    s.box((.8,.75,.05),(0,1.3,-1.52),'5c3820'); s.box((.68,.63,.03),(0,1.3,-1.5),'ffdf8a',glow=1.15); s.box((.05,.63,.04),(0,1.3,-1.48),'5c3820'); s.box((.68,.05,.04),(0,1.3,-1.48),'5c3820'); s.box((.92,.1,.14),(0,.9,-1.48),W,bev=.04); s.end_panel()
    return dict(ambient=('dcecff',.74),sun=('fff3e0',1.6,(-40,24)))

def gallery(s):
    s.floor(lambda i,j,x,y:['cfc8c0','c6beb5'][(i//2+j//2)%2],26,24)
    wall=lambda i,j,x,y:'f6f3ee'
    s.walls(wall,nx=4,ny=4) if 0 else s.walls(lambda i,j,x,y:'f6f3ee',nx=26,ny=28)
    s.frame(-1.6,2.35,.66,.86,INK,'ffe08a'); 
    for i,(x,y,r,c) in enumerate(((-1.7,2.5,.16,'e5383b'),(-1.48,2.2,.12,'3f8cff'),(-1.72,2.1,.08,INK))): s.cyl(r,r,.02,(x,y,-1.53),c,(90,0,0),seg=24)
    s.frame(1.6,2.35,.66,.86,INK,'bfe3f7')
    s.poly([(1.35,2.0),(1.6,2.7),(1.75,2.05)],-1.53,'ff6f9c'); s.poly([(1.5,1.98),(1.88,2.0),(1.8,2.55)],-1.52,'2f7d5b'); s.box((.5,.04,.01),(1.6,2.3,-1.51),INK,(0,0,24),bev=0)
    for x in (-1.6,1.6): s.box((.3,.14,.02),(x,1.62,-1.56),W); s.text('RUPEES: YES',.045,(x,1.62,-1.54),INK); s.cyl(.05,.09,.14,(x,3.3,-1.2),INK,(35,0,0)); s.box((.03,.3,.03),(x,3.5,-1.2),INK)
    s.box((.5,.95,.5),(1.72,.47,-.75),'ffffff',bev=.015); s.ball(.17,(1.72,1.1,-.75),'e9ebf0',(1,.8,.8)); s.cyl(.06,.08,.14,(1.72,1.24,-.75),'e9ebf0'); s.ball(.14,(1.72,1.42,-.75),'e9ebf0',(.9,1.15,1)); s.ball(.03,(1.72,1.4,-.6),'e9ebf0'); 
    s.box((.5,.7,.5),(-1.75,.35,-.75),'ffffff',bev=.015); s.torus(.2,.075,(-1.75,.98,-.75),'3f8cff',(0,20,0)); s.ball(.1,(-1.75,.98,-.75),GOLD)
    for x in (-1.2,1.2): s.cyl(.03,.03,.85,(x,.43,-1.15),GOLD); s.ball(.05,(x,.88,-1.15),GOLD); s.cyl(.13,.14,.03,(x,.02,-1.15),GOLD)
    s.box((2.2,.02,.05),(0,3.75,-1.2),INK); 
    for x in (-.7,0,.7): s.cyl(.05,.1,.16,(x,3.6,-1.15),INK,(30,0,0))
    s.begin_panel(); s.panel_wall(lambda *a:'f6f3ee',4,4); s.box((1.5,1.45,.06),(0,1.32,-1.58),GOLD,bev=.02); s.box((1.36,1.31,.03),(0,1.32,-1.55),'fff9ec')
    random.seed(14)
    for i in range(26): c=random.choice(['ff4f79','3f8cff','ffd23f','8d3bff','22b5a5','ff8a3d']); r=random.uniform(.03,.16); x=random.uniform(-.5,.5); y=1.32+random.uniform(-.48,.48); s.cyl(r,r,.012,(x,y,-1.535+i*.0006),c,(90,0,0),seg=18); s.box((r*.3,r*2.6,.01),(x+r*.3,y-r,-1.535+i*.0006),c,(0,0,random.uniform(-40,40)),bev=0)
    s.box((.95,.2,.02),(0,.42,-1.56),W); s.text('"HER SOUL" (PAID)',.085,(0,.42,-1.54),INK); s.end_panel(); s.skirting('d9d2c8',.1)
    return dict(ambient=('fffaf2',.66),sun=('fff6e6',1.5,(-44,20)),lamps=[((-1.6,3.0,-.8),'fff0c8',12,.2),((1.6,3.0,-.8),'fff0c8',12,.2),((0,3.3,-.7),'fff0c8',14,.2)])

def quiz(s):
    s.floor(lambda i,j,x,y:['4a2fd0','6a4bf0','3b25a8','ff5fb0'][(i//2+(j//2)*3)%4],26,24)
    wall=lambda i,j,x,y:['2b1a7a','321f8c'][(i//4)%2]
    s.walls(wall)
    s.cyl(1.05,1.05,.03,(0,.015,.05),'ffd23f',seg=48); s.cyl(.97,.97,.034,(0,.017,.05),'ff7ac0',seg=48)
    for sx in (-1,1):
        s.box((.8,.95,.5),(sx*1.72,.48,-.8),'ff4f9f',bev=.08); s.box((.9,.09,.6),(sx*1.72,.99,-.8),GOLD,bev=.04); s.box((.5,.36,.03),(sx*1.72,.55,-.54),'1c1050'); s.text(['0','999'][sx<0],.26,(sx*1.72,.55,-.51),'7dff9a',glow=1.4); s.cyl(.09,.11,.06,(sx*1.72,1.07,-.72),W); s.ball(.09,(sx*1.72,1.1,-.72),['e5383b','55e07a'][sx<0],(1,.8,1))
        s.text(['HIM','HER'][sx<0],.15,(sx*1.72,.86,-.54),W)
        s.text('?',.95,(sx*1.62,2.6,-1.55),['7de3ff','ffd23f'][sx>0],(0,0,-sx*12),glow=1.2)
        for i in range(4): s.box((.06,1.0,.06),(sx*(1.35+i*.22),4.0,-1.4),['ff7ac0','ffd23f','7de3ff','9fe8b0'][i],glow=1.6)
    for i in range(19):
        a=math.pi*i/18; s.ball(.07,(math.cos(a)*1.22,2.05+math.sin(a)*1.05,-1.5),'fff0b0' if i%2 else 'ff9ecb',glow=2.0,seg=10)
    for sx in (-1,1):
        for i in range(8): s.ball(.07,(sx*1.22,.25+i*.24,-1.5),'fff0b0' if i%2 else 'ff9ecb',glow=2.0,seg=10)
    s.box((2.0,.46,.1),(0,2.55,-1.52),'ff4f9f',bev=.1); s.text('DO YOU EVEN',.14,(0,2.65,-1.45),W); s.text('KNOW HER?',.17,(0,2.47,-1.45),GOLD)
    s.begin_panel(); s.box((2,2.2,.06),(0,1.1,-1.63),'1c1050'); s.box((1.8,1.0,.03),(0,1.55,-1.59),'4a7dff',glow=.8); s.text('HER BIRTHDAY?',.185,(0,1.78,-1.565),W,glow=1.1); s.text('HE SAID: "SUMMER"',.125,(0,1.42,-1.565),'ffe45e',glow=1.1)
    for k,(x,t,c) in enumerate(((-.46,'WRONG','e5383b'),(.46,'SO WRONG','e5383b'))): s.box((.84,.34,.05),(x,.7,-1.58),c,bev=.08); s.text(t,.13,(x,.7,-1.54),W)
    s.end_panel(); s.skirting('ff4f9f',.1)
    return dict(ambient=('d5c8ff',.78),sun=('fff0ff',1.5,(-42,20)),lamps=[((0,2.6,-.6),'ffd9f0',22,.5)])

def court(s):
    s.floor(lambda i,j,x,y:['e6dccb','d6c8b0','e6dccb','cbb99c'][(i%2)*2+(j%2)],18,17)
    s.box((1.6,.014,4.0),(0,.008,1.0),'8c1f2f',bev=0); 
    for x in (-.74,.74): s.box((.06,.016,4.0),(x,.009,1.0),GOLD,bev=0)
    wall=lambda i,j,x,y:('7d4a28' if i%5 else '6b3d20') if y<2.6 else 'e9dcc3'
    s.walls(wall); s.box((4.4,.1,.09),(0,2.62,-1.6),'a8713f')
    for sx in (-1,1):
        s.cyl(.17,.17,3.6,(sx*1.42,1.95,-1.35),'f5efe2',seg=20); s.box((.48,.16,.44),(sx*1.42,.08,-1.35),'e0d6c2'); s.box((.5,.18,.46),(sx*1.42,3.82,-1.35),'e0d6c2'); s.torus(.17,.035,(sx*1.42,.2,-1.35),'e0d6c2',(90,0,0))
        s.box((.12,.95,2.0),(sx*1.62,.48,-.05),'8a5230',bev=.02); s.box((.2,.08,2.1),(sx*1.62,.98,-.05),'a8713f',bev=.03)
        for i in range(4): s.box((.02,.6,.36),(sx*1.55,.48,-.8+i*.5),'9c6238',bev=.01)
        s.box((.03,2.2,.03),(sx*1.95,2.0,-1.45),GOLD); s.poly([(sx*1.95,3.0),(sx*1.95+sx*-.0-.2,2.9),(sx*1.95-.18,2.0),(sx*1.95+.14,2.1)],-1.44,['3a63c9','c2355f'][sx>0],th=.03)
    # scales over the bench
    s.cyl(.03,.04,1.0,(0,3.15,-1.45),GOLD); s.box((1.2,.05,.05),(0,3.6,-1.45),GOLD,(0,0,-14)); s.ball(.08,(0,3.66,-1.45),GOLD)
    for sx,dy in ((-1,.14),(1,-.14)): 
        for d in (-.12,.12): s.box((.015,.4,.015),(sx*.57+d*.5,3.4+dy,-1.45),GOLD,(0,0,-d*140),bev=0)
        s.cyl(.2,.08,.08,(sx*.57,3.18+dy,-1.45),GOLD)
    s.text('HER',.12,(-.57,3.42,-1.3),W); s.text('HIM',.12,(.57,2.9,-1.3),INK)
    s.begin_panel(); s.box((2,2.2,.06),(0,1.1,-1.63),'7d4a28'); s.box((1.9,1.35,.12),(0,.7,-1.57),'8a5230',bev=.03); s.box((2.0,.12,.2),(0,1.42,-1.53),'a8713f',bev=.03)
    for x in (-.62,0,.62): s.box((.5,.95,.03),(x,.68,-1.5),'9c6238',bev=.03)
    s.box((1.1,.3,.03),(0,.72,-1.475),GOLD); s.text('JUDGE: ALSO HER',.115,(0,.72,-1.455),INK); s.box((.75,.95,.08),(0,1.85,-1.58),'5a2f24',bev=.08); s.box((.6,.8,.06),(0,1.85,-1.55),'b3224a',bev=.08); s.end_panel(); s.skirting('5a2f24')
    return dict(ambient=('fff4e2',.72),sun=('fff0d0',1.8,(-42,22)))

ORDER=[restaurant,gym,road,beach,airport,supermarket,cricket,wedding,office,fair,clinic,camp,library,flatpack,gaming,dogpark,snow,gallery,quiz,court]
if __name__=='__main__':
    import os
    res=int(os.environ.get('RES','1024')); sm=int(os.environ.get('SM','48')); out=os.environ.get('OUT',OUT)
    names=sys.argv[1:] or [f.__name__ for f in ORDER]
    for f in ORDER:
        if f.__name__ in names:
            s=R(); kw=f(s); s.bake(f.__name__,out,res=res,samples=sm,**kw)
