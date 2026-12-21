# Project file templates for gen_demo_yy.py (GameMaker 2024.14 format)
import os

T_OBJECT = r'''{
  "$GMObject":"",
  "%%Name":"%s",
  "eventList":[
%s
  ],
  "managed":true,
  "name":"%s",
  "overriddenProperties":[],
  "parent":{
    "name":"Objects",
    "path":"folders/Demo/Objects.yy",
  },
  "parentObjectId":null,
  "persistent":%s,
  "physicsAngularDamping":0.1,
  "physicsDensity":0.5,
  "physicsFriction":0.2,
  "physicsGroup":1,
  "physicsKinematic":false,
  "physicsLinearDamping":0.1,
  "physicsObject":false,
  "physicsRestitution":0.1,
  "physicsSensor":false,
  "physicsShape":1,
  "physicsShapePoints":[],
  "physicsStartAwake":true,
  "properties":[],
  "resourceType":"GMObject",
  "resourceVersion":"2.0",
  "solid":false,
  "spriteId":%s,
  "spriteMaskId":null,
  "visible":true,
}'''
T_EVENT = r'''    {"$GMEvent":"v1","%%Name":"","collisionObjectId":null,"eventNum":%d,"eventType":%d,"isDnD":false,"name":"","resourceType":"GMEvent","resourceVersion":"2.0",},'''
T_ROOM = r'''{
  "$GMRoom":"v1",
  "%%Name":"%s",
  "creationCodeFile":"",
  "inheritCode":false,
  "inheritCreationOrder":false,
  "inheritLayers":false,
  "instanceCreationOrder":[
%s
  ],
  "isDnd":false,
  "layers":[
    {"$GMRInstanceLayer":"","%%Name":"Instances","depth":0,"effectEnabled":true,"effectType":null,"gridX":32,"gridY":32,"hierarchyFrozen":false,"inheritLayerDepth":false,"inheritLayerSettings":false,"inheritSubLayers":true,"inheritVisibility":true,"instances":[
%s
      ],"layers":[],"name":"Instances","properties":[],"resourceType":"GMRInstanceLayer","resourceVersion":"2.0","userdefinedDepth":false,"visible":true,},
    {"$GMRBackgroundLayer":"","%%Name":"Background","animationFPS":30.0,"animationSpeedType":0,"colour":4280227346,"depth":100,"effectEnabled":true,"effectType":null,"gridX":32,"gridY":32,"hierarchyFrozen":false,"hspeed":0.0,"htiled":false,"inheritLayerDepth":false,"inheritLayerSettings":false,"inheritSubLayers":true,"inheritVisibility":true,"layers":[],"name":"Background","properties":[],"resourceType":"GMRBackgroundLayer","resourceVersion":"2.0","spriteId":null,"stretch":false,"userdefinedAnimFPS":false,"userdefinedDepth":false,"visible":true,"vspeed":0.0,"vtiled":false,"x":0,"y":0,},
  ],
  "name":"%s",
  "parent":{
    "name":"Rooms",
    "path":"folders/Demo/Rooms.yy",
  },
  "parentRoom":null,
  "physicsSettings":{
    "inheritPhysicsSettings":false,
    "PhysicsWorld":false,
    "PhysicsWorldGravityX":0.0,
    "PhysicsWorldGravityY":10.0,
    "PhysicsWorldPixToMetres":0.1,
  },
  "resourceType":"GMRoom",
  "resourceVersion":"2.0",
  "roomSettings":{
    "Height":720,
    "inheritRoomSettings":false,
    "persistent":false,
    "Width":1280,
  },
  "sequenceId":null,
  "views":[
%s
  ],
  "viewSettings":{
    "clearDisplayBuffer":true,
    "clearViewBackground":false,
    "enableViews":false,
    "inheritViewSettings":false,
  },
  "volume":1.0,
}'''
T_INSTANCE = r'''        {"$GMRInstance":"v4","%%Name":"%s","colour":4294967295,"frozen":false,"hasCreationCode":false,"ignore":false,"imageIndex":0,"imageSpeed":1.0,"inheritCode":false,"inheritedItemId":null,"inheritItemSettings":false,"isDnd":false,"name":"%s","objectId":{"name":"%s","path":"objects/%s/%s.yy",},"properties":[],"resourceType":"GMRInstance","resourceVersion":"2.0","rotation":0.0,"scaleX":1.0,"scaleY":1.0,"x":0.0,"y":0.0,},'''
T_VIEW = r'''    {"hborder":32,"hport":720,"hspeed":-1,"hview":720,"inherit":false,"objectId":null,"vborder":32,"visible":false,"vspeed":-1,"wport":1280,"wview":1280,"xport":0,"xview":0,"yport":0,"yview":0,},'''
T_SCRIPT = r'''{
  "$GMScript":"v1",
  "%%Name":"%s",
  "isCompatibility":false,
  "isDnD":false,
  "name":"%s",
  "parent":{"name":"Scripts","path":"folders/Demo/Scripts.yy",},
  "resourceType":"GMScript",
  "resourceVersion":"2.0",
}'''
T_PROJECT = r'''{
  "$GMProject":"v1",
  "%%Name":"@PROJECT",
  "AudioGroups":[
    {"$GMAudioGroup":"v1","%%Name":"audiogroup_default","exportDir":"","name":"audiogroup_default","resourceType":"GMAudioGroup","resourceVersion":"2.0","targets":-1,},
  ],
  "configs":{"children":[{"children":[],"name":"Autotest",},],"name":"Default",},
  "defaultScriptType":0,
  "Folders":[
%s
  ],
  "ForcedPrefabProjectReferences":[],
  "IncludedFiles":[
%s
  ],
  "isEcma":false,
  "LibraryEmitters":[],
  "MetaData":{
    "IDEVersion":"2024.14.4.222",
  },
  "name":"@PROJECT",
  "resources":[
%s
  ],
  "resourceType":"GMProject",
  "resourceVersion":"2.0",
  "RoomOrderNodes":[
%s
  ],
  "templateType":"game",
  "TextureGroups":[
    {"$GMTextureGroup":"","%%Name":"Default","autocrop":true,"border":2,"compressFormat":"bz2","customOptions":"","directory":"","groupParent":null,"isScaled":true,"loadType":"default","mipsToGenerate":0,"name":"Default","resourceType":"GMTextureGroup","resourceVersion":"2.0","targets":-1,},
  ],
}'''

def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'w', encoding='utf-8', newline='\n').write(text)


def object_yy(name, events, sprite, persistent='false', folder=None):
    ref = 'null' if sprite is None else '{"name":"%s","path":"sprites/%s/%s.yy",}' % (sprite, sprite, sprite)
    text = T_OBJECT % (name, '\n'.join(T_EVENT % e for e in events), name, persistent, ref)
    return text if folder is None else text.replace('"name":"Objects",', '"name":"%s",' % folder).replace('folders/Demo/Objects.yy', 'folders/%s.yy' % folder)


def script_yy(name):
    return T_SCRIPT % (name, name)


FRAME, LAYER = '7e37c094-088a-5473-b725-e8b60e433eed', '3ee9ca82-89c9-5393-8735-fc1870bb1f6f'
T_WHITE = r'''{
  "$GMSprite":"v2",
  "%Name":"spr_profiler",
  "bboxMode":0,
  "bbox_bottom":7,
  "bbox_left":0,
  "bbox_right":7,
  "bbox_top":0,
  "collisionKind":1,
  "collisionTolerance":0,
  "DynamicTexturePage":false,
  "edgeFiltering":false,
  "For3D":false,
  "frames":[
    {"$GMSpriteFrame":"v1","%Name":"7e37c094-088a-5473-b725-e8b60e433eed","name":"7e37c094-088a-5473-b725-e8b60e433eed","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},
  ],
  "gridX":0,
  "gridY":0,
  "height":8,
  "HTile":false,
  "layers":[
    {"$GMImageLayer":"","%Name":"3ee9ca82-89c9-5393-8735-fc1870bb1f6f","blendMode":0,"displayName":"default","isLocked":false,"name":"3ee9ca82-89c9-5393-8735-fc1870bb1f6f","opacity":100.0,"resourceType":"GMImageLayer","resourceVersion":"2.0","visible":true,},
  ],
  "name":"spr_profiler",
  "nineSlice":null,
  "origin":0,
  "parent":{
    "name":"GMProfiler",
    "path":"folders/GMProfiler.yy",
  },
  "preMultiplyAlpha":false,
  "resourceType":"GMSprite",
  "resourceVersion":"2.0",
  "sequence":{
    "$GMSequence":"v1",
    "%Name":"spr_profiler",
    "autoRecord":true,
    "backdropHeight":768,
    "backdropImageOpacity":0.5,
    "backdropImagePath":"",
    "backdropWidth":1366,
    "backdropXOffset":0.0,
    "backdropYOffset":0.0,
    "events":{"$KeyframeStore<MessageEventKeyframe>":"","Keyframes":[],"resourceType":"KeyframeStore<MessageEventKeyframe>","resourceVersion":"2.0",},
    "eventStubScript":null,
    "eventToFunction":{},
    "length":1.0,
    "lockOrigin":false,
    "moments":{"$KeyframeStore<MomentsEventKeyframe>":"","Keyframes":[],"resourceType":"KeyframeStore<MomentsEventKeyframe>","resourceVersion":"2.0",},
    "name":"spr_profiler",
    "playback":1,
    "playbackSpeed":30.0,
    "playbackSpeedType":0,
    "resourceType":"GMSequence",
    "resourceVersion":"2.0",
    "showBackdrop":true,
    "showBackdropImage":false,
    "timeUnits":1,
    "tracks":[
      {"$GMSpriteFramesTrack":"","builtinName":0,"events":[],"inheritsTrackColour":true,"interpolation":1,"isCreationTrack":false,"keyframes":{"$KeyframeStore<SpriteFrameKeyframe>":"","Keyframes":[
            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{"0":{"$SpriteFrameKeyframe":"","Id":{"name":"7e37c094-088a-5473-b725-e8b60e433eed","path":"sprites/spr_profiler/spr_profiler.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},},"Disabled":false,"id":"e74b95a3-494a-58da-88ef-96a828e7aaa1","IsCreationKey":false,"Key":0.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},
          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>","resourceVersion":"2.0",},"modifiers":[],"name":"frames","resourceType":"GMSpriteFramesTrack","resourceVersion":"2.0","spriteId":null,"trackColour":0,"tracks":[],"traits":0,},
    ],
    "visibleRange":null,
    "volume":1.0,
    "xorigin":0,
    "yorigin":0,
  },
  "swatchColours":null,
  "swfPrecision":0.5,
  "textureGroupId":{
    "name":"Default",
    "path":"texturegroups/Default",
  },
  "type":0,
  "VTile":false,
  "width":8,
}'''


def white_sprite(folder):
    """spr_profiler: 8 x 8 white pixels. Rectangles made of it are the same on every platform"""
    from PIL import Image
    write(os.path.join(folder, 'spr_profiler.yy'), T_WHITE)
    os.makedirs(os.path.join(folder, 'layers', FRAME), exist_ok=True)
    for f in (os.path.join(folder, FRAME + '.png'), os.path.join(folder, 'layers', FRAME, LAYER + '.png')):
        Image.new('RGBA', (8, 8), (255, 255, 255, 255)).save(f)


def room_yy(name, objects):
    names = ['inst_%s_%d' % (name.upper(), i) for i in range(len(objects))]
    order = '\n'.join('    {"name":"%s","path":"rooms/%s/%s.yy",},' % (n, name, name) for n in names)
    inst = '\n'.join(T_INSTANCE % (n, n, o, o, o) for n, o in zip(names, objects))
    return T_ROOM % (name, order, inst, name, '\n'.join([T_VIEW] * 8))


def project_yy(name, resources, rooms, files=()):
    folders = [("ExtensionCore", "folders/ExtensionCore.yy"), (name, "folders/%s.yy" % name), ("Demo", "folders/Demo.yy"), ("Fonts", "folders/Demo/Fonts.yy"), ("Objects", "folders/Demo/Objects.yy"), ("Rooms", "folders/Demo/Rooms.yy"), ("Scripts", "folders/Demo/Scripts.yy")]
    text = T_PROJECT.replace('@PROJECT', name) % (
        '\n'.join('    {"$GMFolder":"","%%Name":"%s","folderPath":"%s","name":"%s","resourceType":"GMFolder","resourceVersion":"2.0",},' % (n, p, n) for n, p in folders),
        '\n'.join('    {"$GMIncludedFile":"","%%Name":"%s","CopyToMask":-1,"filePath":"datafiles/%s","name":"%s","resourceType":"GMIncludedFile","resourceVersion":"2.0",},' % (f, d, f) for d, f in files),
        '\n'.join('    {"id":{"name":"%s","path":"%s",},},' % r for r in resources),
        '\n'.join('    {"roomId":{"name":"%s","path":"rooms/%s/%s.yy",},},' % (r, r, r) for r in rooms))
    return text
