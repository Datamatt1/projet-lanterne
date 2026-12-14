from pathlib import Path
import math, random
random.seed(117)
res=[]; sub={}; nodes=[]
V=lambda vals:'Vector3('+', '.join(f'{v:.5g}' for v in vals)+')'
def color(h,a=1):
 return 'Color('+', '.join(str(round(int(h[i:i+2],16)/255,5)) for i in (0,2,4))+', '+str(a)+')'
def r(t,k,props):
 if k not in sub:
  sub[k]=k;res.extend([f'[sub_resource type="{t}" id="{k}"]',*props,''])
 return 'SubResource("'+k+'")'
cols={
 'soil':'856061','cut':'c48d68','grass':'43665b','grass2':'537968','ground':'688675','moss':'718c65','road':'c9a88a','road2':'d7b597','gravel':'af9582',
 'house':'e3b58e','house2':'b8866d','shadow':'5d4749','frame':'68464a','trim':'af6e54','gold':'d89e67','roof':'72546f','roof2':'926383','roof3':'ab7189','roof4':'604761',
 'glass':'ffe4a8','lamp':'ffc58b','glass2':'ffd188','cloth':'916f79','cloth2':'466269','stone':'8e8790','stone2':'aa9495','steel':'606d75',
 'trunk':'6c514e','leaf':'4b7772','leaf2':'699385','leaf3':'81a190','leaf4':'426563','bush':'b57a7b','flower':'f0b185','ecru':'f3d9b2'
}
def mat(key):
 props=['albedo_color = '+color(cols[key]),'roughness = 0.86']
 if key in ['glass','glass2','lamp']:
  props+=['emission_enabled = true','emission = '+color(cols[key]),'emission_energy_multiplier = 0.78']
 return r('StandardMaterial3D','M_'+key,props)
def node(name,t,parent=None,props=()):
 a=f'[node name="{name}" type="{t}"'+(f' parent="{parent}"' if parent else '')+']'
 nodes.extend([a,*props,''])
def group(name,parent='.',p=None,rot=None):
 props=[]
 if p:props+=['position = '+V(p)]
 if rot:props+=['rotation = '+V(rot)]
 node(name,'Node3D',parent,props)
 return name if parent=='.' else parent+'/'+name
def mesh(name,parent,p,resource,rot=None):
 props=['position = '+V(p),'mesh = '+resource]
 if rot:props+=['rotation = '+V(rot)]
 node(name,'MeshInstance3D',parent,props)
def box(name,pa,p,s,m,rot=None):
 k='Box_'+m+'_'+'_'.join(f'{x:.4f}'.replace('.','p') for x in s)
 built=r('BoxMesh',k,['material = '+mat(m),'size = '+V(s)])
 mesh(name,pa,p,built,rot)
def cylinder(name,pa,p,top,bottom,height,m,n=10,rot=None):
 vals=(top,bottom,height,n);k='Cyl_'+m+'_'+'_'.join(f'{x:.4f}'.replace('.','p') for x in vals)
 data=['material = '+mat(m),f'top_radius = {top}',f'bottom_radius = {bottom}',f'height = {height}',f'radial_segments = {n}','rings = 0']
 mesh(name,pa,p,r('CylinderMesh',k,data),rot)
def ellipse(name,pa,p,radii,m):
 k='Sphere_'+m+'_'+'_'.join(f'{x:.4f}'.replace('.','p') for x in radii)
 a=r('SphereMesh',k,['material = '+mat(m),'radius = 1.0','height = 2.0','radial_segments = 8','rings = 4'])
 node(name,'MeshInstance3D',pa,['position = '+V(p),'scale = '+V(radii),'mesh = '+a])
def light(name,pa,p,m,e,d):
 node(name,'OmniLight3D',pa,['position = '+V(p),'light_color = '+color(cols[m]),f'light_energy = {e}',f'omni_range = {d}','omni_attenuation = 0.8'])
def marker(n,p):
 node(n,'Marker3D','Markers',['position = '+V(p)])
def collide(name,p,s):
 pa=group(name,'Collisions',p)
 node('Body','StaticBody3D',pa)
 k='Shape_'+name
 node('Bounds','CollisionShape3D',pa+'/Body',['shape = '+r('BoxShape3D',k,['size = '+V(s)])])
def label(n,pa,p,message,size,rot=(0,0,0)):
 node(n,'Label3D',pa,['position = '+V(p),'rotation = '+V(rot),'text = "'+message+'"','font_size = 32','outline_size = 7','pixel_size = '+str(size),'modulate = '+color(cols['ecru']),'outline_modulate = '+color('342638')])
node('HomePlot','Node3D')
terrain=group('Terrain')
box('PaperBottom',terrain,(0,-.52,0),(14.6,.24,10.8),'soil')
box('PaperEdge',terrain,(0,-.34,0),(14.45,.17,10.65),'cut')
box('Field',terrain,(0,-.16,0),(14.3,.28,10.5),'grass')
for i in range(52):
 x=random.uniform(-6.9,6.9);z=random.uniform(-5.0,5.0)
 if (-5.9<x<-1.35 and -3.1<z<1.6) or (1.3<x<5.4 and -3.2<z<1.7): continue
 cylinder('Tuft%02d'%i,terrain,(x,-.011,z),.14,.184,.023,random.choice(['grass2','ground','moss']),5,(0,random.uniform(0,6),0))
coll=group('Collisions')
collide('TerrainFloor',(0,-.17,0),(14.3,.29,10.5))
collide('HouseBlock',(-3.85,.89,-1.30),(3.8,1.8,3.0))
collide('WorkbenchBlock',(3.35,.37,-1.02),(1.72,.74,.66))
root=group('House','.',(-3.85,0,-1.30))
box('StonePlinth',root,(0,.07,0),(3.92,.17,3.08),'stone')
box('CabinBody',root,(0,1.04,0),(3.74,1.84,2.88),'house')
for x in [-1.84,1.84]:
 for z in [-1.43,1.43]:
  box(f'Post{int((x+2)*10)}_{int((z+2)*10)}',root,(x,.99,z),(.14,1.96,.14),'frame')
for i in range(9):
 y=.18+.196*i
 box('SidingFront%02d'%i,root,(0,y,1.448),(3.65,.027,.014),'trim')
 box('SidingSide%02d'%i,root,(1.879,y,0),(.014,.027,2.76),'trim')
box('HeadBeam',root,(0,1.88,1.52),(3.93,.16,.17),'frame')
box('DoorRecess',root,(-.30,.70,1.47),(.92,1.32,.08),'frame')
box('Door',root,(-.30,.68,1.525),(.73,1.17,.064),'shadow')
for i in range(5): box('DoorPlank%d'%i,root,(-.584+i*.138,.67,1.567),(.116,1.09,.027),'trim')
cylinder('DoorKnob',root,(-.085,.66,1.595),.041,.055,.06,'gold',8,(math.pi/2,0,0))
for i in range(3): box('EntryStep%d'%i,root,(-.30,.055+.047*i,1.97-.19*i),(1.28-.12*i,.11+.028*i,.30),'stone2')
def window(n,pa,p,turn=0):
 w=group(n,pa,p,(0,turn,0))
 box('Frame',w,(0,0,0),(.93,.75,.112),'frame')
 box('WarmPane',w,(0,0,.068),(.70,.53,.065),'glass')
 box('Mullion',w,(0,0,.103),(.041,.57,.035),'trim')
 box('Crossbar',w,(0,0,.103),(.73,.042,.035),'trim')
 box('Sill',w,(0,-.376,.09),(1.01,.087,.23),'stone2')
 for side in (-1,1):
  box('ShutterL' if side<0 else 'ShutterR',w,(side*.54,0,.027),(.20,.67,.085),'cloth2',(0,side*.13,0))
window('FrontWindow',root,(.88,1.08,1.47))
window('GardenWindow',root,(1.88,1.08,.32),math.pi/2)
light('WindowSpill',root,(.9,.86,1.86),'glass',1.50,3.25)
roof=group('TiledRoof',root,(0,1.98,0))
# Long sloping strips with scaled overlapping paper tile courses.
for s in [-1,1]:
 tag='L' if s<0 else 'R'
 rot=s*-.45
 for i in range(6):
  x=s*(.17+i*.345);y=.93-abs(x)*.478
  box(tag+'Course%02d'%i,roof,(x,y,0),(.41,.103,3.34),'roof4',(0,0,rot))
  for j in range(12):
   z=-1.52+j*.277+(.031*(i%2))
   shade=['roof','roof2','roof3','roof2','roof'][random.randrange(5)]
   box(tag+'Tile%02d_%02d'%(i,j),roof,(x,y+.074+(random.random()-.5)*.021,z),(.389,.067,.265),shade,(0,0,rot))
 for zname,z in [('Front',1.68),('Rear',-1.68)]:
  box(tag+zname+'Fascia',roof,(s*1.13,.40,z),(2.32,.17,.13),'frame',(0,0,rot))
box('Ridge',roof,(0,.995,0),(.18,.15,3.40),'roof3')
for i in range(6):
 x=(i-2.5)*.47
 y=.94-abs(x)*.48
 box('GableSlat%d'%i,roof,(x,y/2,1.455),(.45,y,.109),'house2')
c=group('Chimney',roof,(1.01,.67,-.82))
box('BrickBase',c,(0,.42,0),(.52,.92,.50),'stone')
for i in range(5):
 box('Mortar%d'%i,c,(0,.08+.14*i,.253),(.52,.022,.018),'frame')
box('Cap',c,(0,.89,0),(.67,.14,.62),'stone2')
access=group('Accessories')
def workbench():
 w=group('Workbench',access,(3.35,0,-1.02))
 for i,x in enumerate([-.72,.72]):
  for j,z in enumerate([-.257,.257]):box('Leg%d%d'%(i,j),w,(x,.31,z),(.13,.62,.135),'frame')
 box('CrossBrace',w,(0,.27,-.23),(1.56,.10,.105),'trim')
 box('Apron',w,(0,.584,.265),(1.65,.137,.095),'frame')
 for i in range(5):box('TopBoard%d'%i,w,(0,.718,-.273+i*.14),(1.81,.105,.132),'gold' if i%2==0 else 'trim')
 box('ClampingJaw',w,(.61,.62,.361),(.30,.133,.123),'steel')
 cylinder('Handle',w,(.61,.61,.46),.023,.023,.24,'trim',8,(math.pi/2,0,0))
 box('CuttingBlock',w,(-.41,.80,-.06),(.56,.07,.29),'house')
 for x in [-.54,-.48]: box('Ruler'+str(int(-x*100)),w,(x,.846,-.09),(.025,.025,.31),'gold',(0,.30,0))
 cylinder('ToolCup',w,(.49,.88,-.14),.106,.084,.23,'cloth2',9)
 for j in range(4):cylinder('Tool%d'%j,w,(.445+.029*j,1.03,-.14),.018,.021,.22+.04*(j%2),'gold',6,(.09*j,0,.13*(j-2)))
 label('WorkshopSign',w,(0,.50,.327),'ATELIER',.0036)
workbench()
def lantern(n,pa,p,h):
 la=group(n,pa,p)
 cylinder('Stake',la,(0,h*.44,0),.051,.071,h*.88,'frame',8)
 box('Bottom',la,(0,h*.89,0),(.28,.048,.29),'frame')
 box('Plaque',la,(0,h*.99,0),(.195,.22,.20),'lamp')
 for x in [-.113,.113]:
  for z in [-.11,.11]:box(f'Corner{int((x+.2)*100)}_{int((z+.2)*100)}',la,(x,h*.99,z),(.028,.24,.028),'frame')
 cylinder('Hood',la,(0,h*1.14,0),.105,.223,.126,'roof2',4,(0,math.pi/4,0))
 light('WarmHalo',la,(0,h*.98,.08),'lamp',1.35,3.30)
lantern('DoorLantern',access,(-1.88,0,.64),.91)
lantern('WorkshopLantern',access,(4.56,0,-.33),1.16)
lantern('ExitLantern',access,(2.30,0,4.76),.91)
for j,pos in enumerate([(4.24,0,-1.63),(4.85,0,-1.48)]):
 b=group('WoodCrate%d'%j,access,pos,(0,.22+j*.21,0))
 box('Sides',b,(0,.22,0),(.58,.42,.52),'shadow')
 for i in range(4):
  box('Board%d'%i,b,(0,.071+i*.098,.274),(.60,.071,.036),'trim')
 for i,x in enumerate([-.24,.24]):box('Endpiece%d'%i,b,(x,.21,.301),(.072,.40,.038),'frame')
pad=group('ExpansionPlot')
for i,x in enumerate([2.10,4.88]):
 for j,z in enumerate([-3.54,-2.36]):
  box('Peg%d%d'%(i,j),pad,(x,.12,z),(.13,.27,.12),'trim')
for i in range(11):
 for j,z in enumerate([-3.54,-2.36]):box('ChalkWide%d%d'%(i,j),pad,(2.1+i*.278,.006,z),(.174,.020,.045),'road2')
for i in range(4):
 for j,x in enumerate([2.10,4.88]):box('ChalkSide%d%d'%(i,j),pad,(x,.006,-3.39+i*.26),(.046,.020,.166),'road2')
sign=group('ExpansionSign',pad,(3.5,0,-3.74))
for x in [-.39,.39]:box('Left' if x<0 else 'Right',sign,(x,.24,0),(.062,.48,.06),'frame')
box('Board',sign,(0,.53,0),(1.23,.29,.085),'shadow')
label('ExpansionText',sign,(0,.53,.052),'FUTUR APPENTIS',.0043)
paths=group('Paths')
checkpoints=[(-4.15,1.00),(-3.83,1.79),(-3.20,2.33),(-2.39,2.58),(-1.53,2.70),(-.70,2.94),(.18,3.19),(.95,3.59),(1.55,4.05),(1.82,4.82),(1.88,5.18)]
branch=[(-.70,2.94),(.17,2.35),(.95,1.63),(1.7,.98),(2.42,.51),(3.12,.08),(3.28,-.45)]
for tag,segments in [('Main',checkpoints),('Workshop',branch)]:
 for i,(a,b) in enumerate(zip(segments,segments[1:])):
  x=(a[0]+b[0])/2;z=(a[1]+b[1])/2;dx=b[0]-a[0];dz=b[1]-a[1]
  cylinder(tag+'Chalk%02d'%i,paths,(x,.003+i*.0013+(0.017 if tag=='Workshop' else 0),z),.57,.61,.035,['road','road2','road'][i%3],7,(0,math.atan2(dx,dz),0))
  for k in range(3):
   ox=random.uniform(-.42,.42);oz=random.uniform(-.28,.28)
   ellipse(tag+'Pebble%02d%d'%(i,k),paths,(x+ox,.031,z+oz),(.07,.025,.043),random.choice(['gravel','stone2','road2']))
edge=group('VillageSign','.',(2.71,0,4.38))
box('Post',edge,(0,.38,0),(.085,.76,.081),'frame')
box('ArrowBoard',edge,(-.12,.75,0),(.88,.249,.087),'trim',(0,0,-.075))
label('Destination',edge,(-.118,.752,.055),'VILLAGE',.0043,(0,0,-.075))
markers=group('Markers')
marker('ArrivalFromVillage',(1.83,.04,4.54))
marker('ExitToVillage',(1.89,.04,5.20))
marker('WorkshopInteraction',(3.35,.05,-.36))
marker('ExpansionAnchor',(3.46,.04,-2.97))
forest=group('Grove')
for i,(x,z) in enumerate([(-6.35,-3.93),(-4.84,-4.38),(-2.91,-4.55),(-.95,-4.37),(.84,-4.22),(5.53,-3.91),(6.16,-2.58),(-6.35,-.73),(-6.04,1.85),(5.95,2.29),(5.62,3.82)]):
 s=.83+.41*random.random()
 t=group('PaperTree%02d'%i,forest,(x,0,z),(0,random.uniform(0,6),0))
 cylinder('Trunk',t,(0,.43*s,0),.079*s,.145*s,.86*s,'trunk',7)
 for j,(xx,yy,zz,rr) in enumerate([(0,.95,0,.52),(-.20,1.25,0,.56),(.22,1.28,.03,.48),(-.04,1.64,.07,.47),(.14,1.48,-.22,.40)]):
  ellipse('Crown%d'%j,t,(xx*s,yy*s,zz*s),(rr*s,rr*.69*s,rr*.87*s),['leaf4','leaf','leaf2','leaf3','leaf'][j])
for i in range(40):
 x=random.uniform(-6.7,6.7);z=random.uniform(-5,5)
 if abs(x)<5.2 and z>-3.7:continue
 a=group('Brush%02d'%i,forest,(x,0,z))
 ellipse('Base',a,(0,.105,0),(.22,.13,.16),random.choice(['moss','leaf','leaf2']))
 if i%3==0:
  for j in range(3): ellipse('Bud%d'%j,a,(-.13+.11*j,.20+.045*(j%2),.04),(.05,.048,.040),random.choice(['bush','flower','ecru']))
lighting=group('PreviewLighting')
env=r('Environment','Evening',['background_mode = 1','background_color = '+color('302940'),'ambient_light_source = 3','ambient_light_color = '+color('b5a4ce'),'ambient_light_energy = 0.52','tonemap_mode = 0'])
node('PaperSky','WorldEnvironment',lighting,['environment = '+env])
node('Moon','DirectionalLight3D',lighting,['rotation_degrees = Vector3(-54, -36, 0)','light_color = '+color('b6cdf3'),'light_energy = 0.73','shadow_enabled = true'])
node('PreviewCamera','Camera3D','.',['position = Vector3(10.5, 10.1, 14.4)','rotation = Vector3(-0.49, 0.63, 0)','projection = 1','current = true','size = 16.8'])
out=Path(__file__).with_name('home_plot.tscn')
out.write_text(f'[gd_scene load_steps={len(sub)+1} format=3]\n\n'+'\n'.join(res+nodes),encoding='utf-8')
