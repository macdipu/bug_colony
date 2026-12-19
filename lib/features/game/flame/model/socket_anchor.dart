import 'package:flame_3d/components.dart';
import 'package:flame_3d/core.dart';

/// Something that can report where an attachment socket sits.
abstract interface class SocketSource {
  /// Writes the socket pose, in the source's parent space, into [out].
  /// Returns false when the source has no such socket.
  bool sampleSocket(Matrix4 out);
}

/// Holds attachments (carried items) at a [SocketSource]'s socket, or at
/// a fixed fallback offset when there is no source or it has no socket.
///
/// Add it after the source's component: children update in order, so the
/// source's animation clock has already advanced when this copies the pose
/// and the item never lags the head by a frame.
class SocketAnchor extends Component3D {
  SocketAnchor({required Vector3 fallback, super.children})
    : _fallback = fallback.clone() {
    _useFallback();
  }

  final Vector3 _fallback;

  /// Where the attachments follow; null pins them at the fallback.
  SocketSource? source;

  /// Skips sampling while nothing is attached (hidden items).
  bool active = true;

  final Matrix4 _pose = Matrix4.zero();
  final Matrix3 _rotation = Matrix3.zero();

  @override
  void update(double dt) {
    if (active) follow();
  }

  /// Copies the current socket pose (or the fallback) into this transform.
  void follow() {
    final source = this.source;
    if (source == null || !source.sampleSocket(_pose)) {
      _useFallback();
      return;
    }
    final m = _pose.storage;
    position.setValues(m[12], m[13], m[14]);
    _pose.copyRotation(_rotation);
    rotation.setFromRotation(_rotation);
  }

  void _useFallback() {
    position.setFrom(_fallback);
    rotation.setValues(0, 0, 0, 1);
  }
}
