"""A lighter copy of a model for the "low" pictures: <name>.glb -> <name>_low.glb with about the given share of its triangles. The first file is never touched.
blender -b --factory-startup --python tools/blender/lighter.py -- assets/premium/ant/ant_land.glb 0.3 [more files and shares]"""
import bpy, sys, os
args = sys.argv[sys.argv.index('--') + 1:]
for path, share in zip(args[::2], map(float, args[1::2])):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    before = after = 0
    for ob in [o for o in bpy.data.objects if o.type == 'MESH']:
        bpy.context.view_layer.objects.active = ob
        before += len(ob.data.loop_triangles) or sum(len(p.vertices) - 2 for p in ob.data.polygons)
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=0.00001, use_sharp_edge_from_normals=True); bpy.ops.object.mode_set(mode='OBJECT')
        m = ob.modifiers.new('less', 'DECIMATE'); m.ratio = share; m.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=m.name)
        after += len(ob.data.polygons)
    out = path[:-4] + '_low.glb'
    # (painted models: no normals and no material in the file, the wind stands in the alpha of the colour)
    plain = b'"materials"' not in open(path, 'rb').read()[:200000]
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_yup=True, export_materials='NONE' if plain else 'EXPORT', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_normals=not plain, export_texcoords=True, export_animations=False)
    print('LIGHTER', os.path.basename(out), before, '->', after, 'triangles,', os.path.getsize(path) // 1024, '->', os.path.getsize(out) // 1024, 'KB')
