import 'dart:convert';
import 'dart:typed_data';

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';

/// Reads the triangles of a static GLB from tool/models (first mesh, first
/// primitive: POSITION, NORMAL, TEXCOORD_0, indices) into a [Geometry].
///
/// flame_3d hands out parsed surfaces with positions and indices only, so
/// props that get baked into one shared mesh (DecorBaker) read their GLB
/// here instead. Joints and weights are ignored: the generator binds static
/// props to one root bone with an identity bind pose, and node transforms
/// are rejected rather than silently dropped.
Geometry parseStaticGlb(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  if (bytes.length < 28 || data.getUint32(0, Endian.little) != 0x46546C67) {
    throw const FormatException('not a GLB file');
  }
  final jsonLength = data.getUint32(12, Endian.little);
  final json = jsonDecode(
    utf8.decode(bytes.sublist(20, 20 + jsonLength)),
  ) as Map<String, dynamic>;
  final binStart = 20 + jsonLength + 8;

  for (final node in json['nodes'] as List<dynamic>) {
    final n = node as Map<String, dynamic>;
    if (n.containsKey('matrix') ||
        n.containsKey('translation') ||
        n.containsKey('rotation') ||
        n.containsKey('scale')) {
      throw FormatException('node ${n['name']} has a transform');
    }
  }

  final accessors = json['accessors'] as List<dynamic>;
  final views = json['bufferViews'] as List<dynamic>;
  final meshes = json['meshes'] as List<dynamic>;
  final primitive =
      ((meshes.first as Map<String, dynamic>)['primitives'] as List<dynamic>)
              .first
          as Map<String, dynamic>;
  final attributes = primitive['attributes'] as Map<String, dynamic>;

  // Byte offset of accessor [index] in the file, and its element count.
  (int, int, int) locate(int index) {
    final a = accessors[index] as Map<String, dynamic>;
    final v = views[a['bufferView'] as int] as Map<String, dynamic>;
    if ((v['byteStride'] as int? ?? 0) != 0) {
      throw const FormatException('interleaved buffers are not supported');
    }
    final offset =
        binStart +
        (v['byteOffset'] as int? ?? 0) +
        (a['byteOffset'] as int? ?? 0);
    return (offset, a['count'] as int, a['componentType'] as int);
  }

  Float32List floats(String name, int width) {
    final (offset, count, type) = locate(attributes[name] as int);
    if (type != 5126) throw FormatException('$name is not float');
    final out = Float32List(count * width);
    for (var i = 0; i < out.length; i++) {
      out[i] = data.getFloat32(offset + i * 4, Endian.little);
    }
    return out;
  }

  final positions = floats('POSITION', 3);
  final normals = floats('NORMAL', 3);
  final uvs = floats('TEXCOORD_0', 2);
  final (indexOffset, indexCount, indexType) = locate(
    primitive['indices'] as int,
  );

  final geometry = Geometry();
  geometry.positions.addAll(positions);
  geometry.normals.addAll(normals);
  geometry.uvs.addAll(uvs);
  for (var i = 0; i < indexCount; i++) {
    geometry.indices.add(switch (indexType) {
      5121 => data.getUint8(indexOffset + i),
      5123 => data.getUint16(indexOffset + i * 2, Endian.little),
      5125 => data.getUint32(indexOffset + i * 4, Endian.little),
      _ => throw FormatException('index type $indexType'),
    });
  }
  return geometry;
}
