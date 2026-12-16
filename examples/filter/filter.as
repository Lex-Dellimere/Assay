// drops packets about to expire and telnet over TCP
fn allow(packet: uint8[]) -> bool {
  if (packet.length < 24 || packet[0] >> 4 != 4) {
    return false;
  }
  if (packet[8] < 2) {
    return false;
  }
  var port: int32 = (int32)packet[22] << 8 | (int32)packet[23];
  if (packet[9] == 6 && port == 23) {
    return false;
  }
  return true;
}
