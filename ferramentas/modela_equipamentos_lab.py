"""Blender 4.3+: gera quatro modelos GLB com peças separadas para Godot.
blender -b -t 2 --python ferramentas/modela_equipamentos_lab.py -- assets/lab/equipamentos/modelos
Frente Blender -Y => Godot +Z, base no chão. Medidas em metros.
"""
import bpy, bmesh, math, sys, pathlib, random
from mathutils import Vector
from math import sin,cos,pi
OUT=pathlib.Path(sys.argv[-1]).resolve(); OUT.mkdir(parents=True,exist_ok=True)
PAL={'preto':'17131b','verde':'9da367','verde_sombra':'676f45','ferro':'b5a0ac','ferro_escuro':'655568','cobre':'cf906a','cobre_escuro':'925b48','ferrugem':'af515b','amarelo':'f3cc53','creme':'e9dac0','tela':'233f40','ciano':'60d1c4','liquido':'a8d957','agua':'2faaa8','vidro':'86c6ba','interior':'403440'}
M={}
def mat(n, color, alpha=1, emission=0):
    m=bpy.data.materials.new(n); c=tuple(int(color[i:i+2],16)/255 for i in (0,2,4))
    def sr(v): return v/12.92 if v<.04045 else ((v+.055)/1.055)**2.4
    rgba=tuple(sr(v) for v in c)+(alpha,)
    m.diffuse_color=rgba; m.use_backface_culling=(n=='preto'); m.use_nodes=True; b=m.node_tree.nodes.get('Principled BSDF'); b.inputs['Base Color'].default_value=rgba; b.inputs['Roughness'].default_value=.87; b.inputs['Metallic'].default_value=0; b.inputs['Specular IOR Level'].default_value=.18; b.inputs['Alpha'].default_value=alpha
    if alpha<1: m.surface_render_method='DITHERED'
    if emission: b.inputs['Emission Color'].default_value=rgba; b.inputs['Emission Strength'].default_value=emission
    return m
def reset():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    M.clear()
    for n,c in PAL.items(): M[n]=mat(n,c,1,.2 if n in ('ciano','amarelo','liquido','agua') else 0)
    M['vidro_verde']=mat('vidro_verde','88c34b',.25,.05)
    M['vidro_agua']=mat('vidro_agua','53bcb6',.24,.05)
    M['vidro_quebrado']=mat('vidro_quebrado','8ac6b9',.6,0)
    M['bolha_verde']=mat('bolha_verde','c3df7a',1,.15)
    M['bolha_azul']=mat('bolha_azul','8cdbd3',1,.15)
def invert_shell(obj):
    # Only the back faces of the expanded shell draw; do not cover the painted metal.
    bpy.context.view_layer.objects.active=obj
    for mod in list(obj.modifiers): bpy.ops.object.modifier_apply(modifier=mod.name)
    bm=bmesh.new();bm.from_mesh(obj.data);bmesh.ops.reverse_faces(bm,faces=list(bm.faces));bm.to_mesh(obj.data);bm.free();obj.data.update()
def assign(obj,n,m):
    obj.name=n
    obj.data.materials.append(M[m]);
    if m=='preto' and (n.endswith('_borda') or n.endswith('_contorno')) and not n.startswith(('cano','cobre')): invert_shell(obj)
    return obj
def box(n,p,s,m,bev=.03,rot=None):
    bpy.ops.mesh.primitive_cube_add(size=1,location=p); o=bpy.context.object; o.dimensions=s
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if rot: o.rotation_euler=rot
    if bev:
        mod=o.modifiers.new('quina','BEVEL');mod.width=bev;mod.segments=1
        mod=o.modifiers.new('normais','WEIGHTED_NORMAL')
    return assign(o,n,m)
def cyl(n,p,r,h,m,verts=12,rot=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=r,depth=h,location=p);o=bpy.context.object
    if rot:o.rotation_euler=rot
    return assign(o,n,m)
def disk(n,p,r,h,m):return cyl(n,p,r,h,m,12,(pi/2,0,0))
def ring(n,p,r,minor,m,major=16,segments=6):
    bpy.ops.mesh.primitive_torus_add(major_segments=major,minor_segments=segments,location=p,major_radius=r,minor_radius=minor);return assign(bpy.context.object,n,m)
def mesh(n,vs,fs,m):
    me=bpy.data.meshes.new(n);me.from_pydata(vs,[],fs);me.update();o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);return assign(o,n,m)
def tube(n,points,r,m,segments=8):
    # continuous faceted pipe with bevel-like transitions; cap both ends
    vs=[];fs=[]
    for i,p in enumerate(points):
        p=Vector(p); d=(Vector(points[min(i+1,len(points)-1)])-Vector(points[max(i-1,0)])).normalized()
        side=d.cross(Vector((0,1,0))).normalized()
        if side.length<.1:side=d.cross(Vector((1,0,0))).normalized()
        up=d.cross(side)
        vs += [tuple(p+r*(side*cos(2*pi*k/segments)+up*sin(2*pi*k/segments))) for k in range(segments)]
    for i in range(len(points)-1):
        for k in range(segments):fs.append((i*segments+k,i*segments+(k+1)%segments,(i+1)*segments+(k+1)%segments,(i+1)*segments+k))
    fs.extend([tuple(reversed(range(segments))),tuple((len(points)-1)*segments+k for k in range(segments))])
    if m=='preto':fs=[tuple(reversed(f)) for f in fs]
    return mesh(n,vs,fs,m)
def bolt(p,r=.065,axis='front'):
    if axis=='front':
        x,y,z=p;disk('parafuso_contorno',(x,y-.004,z),r*1.18,.025,'preto');disk('parafuso',(x,y-.025,z),r,.025,'ferro');box('fenda',(x,y-.043,z),(r*1.2,.008,r*.18),'preto',0,(0,-.62,0))
    else:
        x,y,z=p;cyl('parafuso_contorno',(x,y,z),r*1.18,.026,'preto',8);cyl('parafuso',(x,y,z+.018),r,.025,'ferro',8)
def panel(n,p,s,m,bev=.05):
    x,y,z=p; a,b,c=s
    box(n+'_borda',(x,y+.012,z),(a+.044,b+.028,c+.044),'preto',bev)
    return box(n,(x,y-.013,z),(a,b,c),m,bev)
def shard(n,r,a0,a1,z0,z1,m):
    # glass segment trapezoid with jagged boundary on open front
    a=[a0,a0+(a1-a0)*.33,a0+(a1-a0)*.67,a1]
    levels=[z0,z0+.18,z0+.04,z0+.25]
    vs=[(r*cos(t),r*sin(t),z) for t,z in zip(a,levels)]+[(r*cos(t),r*sin(t),z1) for t in a]
    return mesh(n,vs,[(i,i+1,i+5,i+4) for i in range(3)],m)
def shell(n,r,z0,z1,m,start=0,end=2*pi,seg=16):
    vs=[(r*cos(start+(end-start)*i/seg),r*sin(start+(end-start)*i/seg),z) for z in (z0,z1) for i in range(seg+1)]
    return mesh(n,vs,[(i,i+1,i+seg+2,i+seg+1) for i in range(seg)],m)
def bubble(n,p,r,m):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=r,location=p);return assign(bpy.context.object,n,m)
def chip(n,p,s,m='ferrugem',angle=0):
    # graphic irregular chipped paint, flat on front-facing metal
    x,y,z=p; w,h=s
    pts=[(-.50,-.35),(-.31,.14),(-.1,.08),(.04,.50),(.23,.28),(.5,.38),(.39,-.20),(.08,-.50)]
    vs=[(x+w*u,y,z+h*v) for u,v in pts]
    return mesh(n,vs,[tuple(range(len(vs)))],m)
def tank(broken=False):
    # 1.84m diameter max, 2.86m high. front -Y
    cyl('base_borda',(0,0,.22),.92,.36,'preto',16)
    cyl('base_verde',(0,0,.22),.89,.34,'verde',16)
    cyl('aro_inferior_escuro',(0,0,.43),.82,.12,'preto',16)
    cyl('aro_inferior',(0,0,.46),.79,.10,'ferro',16)
    cyl('tampa_borda',(0,0,2.49),.88,.34,'preto',16)
    cyl('tampa_verde',(0,0,2.49),.85,.31,'verde',16)
    cyl('valvula_borda',(0,0,2.72),.29,.22,'preto',12);cyl('valvula',(0,0,2.75),.25,.18,'ferro',12)
    for i in range(4):
        a=pi/4+i*pi/2
        p=(.78*cos(a),.78*sin(a),.11)
        box('pe_borda',p,(.36,.34,.23),'preto',.065, (0,0,a));box('pe',(p[0],p[1],.13),(.32,.30,.24),'ferro',.055,(0,0,a))
    for x in [-.72,.72]:
        box('haste_borda',(x,0,1.44),(.18,.33,1.94),'preto',.035);box('haste',(x,-.025,1.44),(.13,.31,1.83),'ferro',.025)
        for z in [.57,2.31]:
            panel('terminal',(x,-.17,z),(.25,.16,.22),'ferro',.035);bolt((x,-.27,z),.055)
        side=1 if x>0 else -1
        pts=[(side*.36,0,2.70),(side*.59,0,2.79),(side*.82,0,2.75),(side*.98,0,2.56),(side*.98,0,2.29),(side*.80,0,2.22)]
        if broken and side==1:pts[-1]=(side*1.05,.03,2.12)
        tube('cano_contorno',pts,.125,'preto');tube('cano_cobre',pts,.103,'cobre')
    for z in [.22,2.49]:
        for x in [-.43,.43]: bolt((x,-math.sqrt(.87**2-x*x)-.006,z),.085)
    panel('indicadores',(0,-.88,.23),(.28,.055,.17),'preto',.025)
    for i in range(3): box('led_%d'%i,((i-1)*.075,-.925,.23),(.052,.02,.115),'amarelo',.014)
    chip('descascado_tampa',(.08,-.848,2.52),(.21,.22));chip('descascado_base',(-.25,-.88,.23),(.22,.19))
    # back plate darker ensures zombie sprite remains readable, front transparent
    shell('parede_interna',.69,.52,2.31,'interior',0,pi,10)
    if broken:
        shell('vidro_tras',.71,.52,2.30,'vidro_quebrado',0,pi,9)
        shard('caco_esquerdo',.71,pi,pi*1.29,.52,1.26,'vidro_quebrado')
        shard('caco_direito',.71,1.71*pi,2*pi,1.05,2.3,'vidro_quebrado')
        shard('caco_superior',.71,1.20*pi,1.42*pi,1.82,2.30,'vidro_quebrado')
        cyl('poca',(0,-.16,.526),.36,.012,'liquido',9)
        bubble('vazamento_0',(.46,-.50,.73),.05,'bolha_verde')
    else:
        shell('vidro',.72,.53,2.31,'vidro_verde')
        cyl('superficie_liquido',(0,0,2.02),.685,.018,'liquido',16)
        cyl('piso_liquido',(0,0,.52),.68,.025,'verde_sombra',16)
        for i in range(6):
            a=i*2.4;bubble('bolha_%d'%i,(.39*cos(a),-.3+.18*sin(a),.68+i*.22),.035+.013*(i%3),'bolha_verde')
def computer():
    for x in [-.64,0,.64]:
        box('pe_borda',(x,0,.12),(.39,.53,.24),'preto',.05);box('pe',(x,0,.14),(.34,.48,.25),'ferro',.045);box('perna',(x,.02,.35),(.23,.38,.36),'verde',.035)
    panel('corpo',(0,0,.69),(1.78,.95,.68),'verde',.12)
    box('costas',(0,.28,1.11),(1.45,.35,.65),'verde_sombra',.065)
    panel('cabecote',(0,.12,1.48),(1.61,.66,.70),'verde',.10)
    panel('moldura_crt',(-.34,-.24,1.49),(.92,.12,.59),'ferro',.065)
    panel('tela',(-.34,-.325,1.49),(.70,.055,.45),'tela',.065)
    # raised waveform is its own mesh, can be made animated in Godot
    pts=[(-.665+i*.045,-.368,1.49+sin(i*.73)*.135) for i in range(15)]
    tube('onda_crt',pts,.018,'ciano',5)
    for x,z in [(-.75,1.72),(.07,1.72),(-.75,1.26),(.07,1.26)]:bolt((x,-.317,z),.047)
    panel('ventilacao',(.44,-.24,1.66),(.46,.12,.19),'cobre',.028)
    for i in range(3):box('ranhura',(.44,-.322,1.60+i*.06),(.34,.025,.022),'preto',.007)
    for i,x in enumerate([.29,.61]):
        disk('medidor_borda',(x,-.295,1.37),.155,.08,'preto')
        disk('medidor',(x,-.35,1.37),.135,.025,'creme')
        box('ponteiro_%d'%i,(x+.022,-.37,1.4),(.024,.012,.115),'ferrugem',.004,(0,.7,0))
        disk('eixo',(x,-.38,1.37),.022,.025,'preto')
    # console angled up towards rear
    box('mesa_borda',(0,-.39,.95),(1.65,.65,.14),'preto',.06,(.24,0,0));box('mesa',(0,-.40,.974),(1.58,.59,.13),'ferro',.045,(.24,0,0))
    for i,(x,m) in enumerate([(-.52,'ciano'),(-.23,'liquido'),(.06,'amarelo')]):
        box('botao_borda',(x,-.50,1.012),(.25,.25,.074),'preto',.025,(.24,0,0));box('botao_%d'%i,(x,-.50,1.038),(.20,.20,.066),m,.025,(.24,0,0))
    cyl('dial_borda',(.40,-.48,1.04),.155,.085,'preto',12);cyl('dial',(.40,-.48,1.08),.132,.075,'ferro',12)
    for i in range(2):
        x=.19+i*.35
        pts=[(x,.18,1.78),(x,.18,1.98),(x,.31,2.08),(x,.47,2.06),(x,.53,1.89)]
        tube('cobre_borda',pts,.10,'preto');tube('cobre',pts,.079,'cobre')
    chip('desgaste',(-.72,-.505,.81),(.17,.15));chip('desgaste_topo',(.64,-.228,1.74),(.14,.16));chip('desgaste_inferior',(.40,-.491,.61),(.20,.13))
def reactor():
    # total diameter <=5.10m (original collider radius 2.55)
    cyl('base_borda',(0,0,.25),2.37,.46,'preto',20)
    cyl('base_aco',(0,0,.25),2.31,.42,'verde',20)
    cyl('anel_borda',(0,0,.54),1.77,.23,'preto',16);cyl('anel_ferro',(0,0,.57),1.70,.18,'ferro',16)
    cyl('tampa_borda',(0,0,2.70),1.73,.31,'preto',16);cyl('tampa',(0,0,2.72),1.65,.27,'ferro',16)
    cyl('coroa_borda',(0,0,2.98),.74,.48,'preto',12);cyl('coroa_metal',(0,0,3.00),.70,.43,'ferro',12)
    for i in range(8):
        a=i*pi/4;box('led_coroa_%d'%i,(.68*cos(a),.68*sin(a),3.0),(.08,.20,.33),'amarelo',.025,(0,0,a))
    for i in range(4):
        a=pi/4+i*pi/2;x,y=cos(a),sin(a)
        box('suporte_borda',(1.75*x,1.75*y,1.62),(.54,.61,2.36),'preto',.08,(0,0,a))
        box('suporte',(1.75*x,1.75*y,1.62),(.47,.55,2.26),'verde',.065,(0,0,a))
        box('pe_borda',(2.06*x,2.06*y,.24),(.64,.68,.42),'preto',.075,(0,0,a));box('pe',(2.06*x,2.06*y,.28),(.57,.60,.38),'ferro',.055,(0,0,a))
    shell('vidro_reator',1.55,.67,2.58,'vidro_agua',0,2*pi,20)
    cyl('nucleo',(0,0,1.64),.39,1.83,'agua',12)
    # rotor components grouped under a dedicated empty so can spin together
    rotor=bpy.data.objects.new('rotor',None);bpy.context.collection.objects.link(rotor);rotor.location=(0,0,1.65)
    for z,r in [(1.00,.68),(2.28,.68),(1.65,.54)]:
        o=ring('rotor_anel', (0,0,z),r,.105,'ciano',12,5);o.parent=rotor;o.matrix_parent_inverse=rotor.matrix_world.inverted()
    for i in range(4):
        a=i*pi/2;o=box('rotor_aleta',(.57*cos(a),.57*sin(a),1.65),(.33,.16,.72),'ciano',.045,(0,0,a));o.parent=rotor;o.matrix_parent_inverse=rotor.matrix_world.inverted()
    for side in [-1,1]:
        pts=[(side*1.35,-.08,2.16),(side*1.85,-.08,2.16),(side*2.15,-.08,1.87),(side*2.15,-.08,1.1),(side*1.80,-.08,.93),(side*1.40,-.08,.93)]
        tube('cobre_borda',pts,.24,'preto');tube('cobre',pts,.20,'cobre')
        for z in [1.11,1.86]:box('abracadeira',(side*2.14,-.08,z),(.56,.56,.19),'ferro',.045)
    for i in range(6):
        a=i*2.4;bubble('bolha_%d'%i,(.99*cos(a),.99*sin(a),.82+i*.25),.07+.025*(i%3),'bolha_azul')
    chip('desgaste_reator',(-.83,-2.12,.29),(.26,.22));chip('desgaste_reator2',(1.43,-1.49,2.03),(.22,.32))
    panel('placa_risco',(0,-2.31,.31),(1.22,.07,.29),'preto',.035)
    for i in range(4):box('faixa',(-.43+i*.29,-2.367,.31),(.18,.02,.28),'amarelo',.009,(0,.35,0))
    for z in [.57,2.71]:
        for x in [-.75,0,.75]:bolt((x,-math.sqrt(1.7**2-x*x)-.015,z),.11)
def export(name):
    # Merge unmoving opaque meshes by material to minimize separate surfaces/draw calls.
    groups={}
    for o in list(bpy.context.scene.objects):
        if o.type!='MESH' or o.parent or o.name.startswith(('bolha_','vazamento_','led_','onda_crt','botao_','ponteiro_','nucleo','superficie_liquido','vidro','caco')): continue
        groups.setdefault(o.data.materials[0].name,[]).append(o)
    for k,objs in groups.items():
        if len(objs)<2:continue
        bpy.ops.object.select_all(action='DESELECT')
        for o in objs:
            o.select_set(True)
            bpy.context.view_layer.objects.active=o
            for m in list(o.modifiers):
                try:bpy.ops.object.modifier_apply(modifier=m.name)
                except RuntimeError:pass
        bpy.context.view_layer.objects.active=objs[0];bpy.ops.object.join();bpy.context.object.name='estrutura_'+k
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'.glb')),export_format='GLB',export_yup=True,export_apply=True,export_animations=False)
for n,f in [('capsula_inteira',lambda:tank(False)),('capsula_quebrada',lambda:tank(True)),('computador_cientifico',computer),('reator_central',reactor)]:
    reset();f();export(n)
