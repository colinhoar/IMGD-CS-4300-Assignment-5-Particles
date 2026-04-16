struct Particle {
  pos: vec2f,
  vel: vec2f,
  life: f32
};

@group(0) @binding(0) var<uniform> frame: f32;
@group(0) @binding(1) var<uniform> res:   vec2f;
@group(0) @binding(2) var<storage, read_write> state: array<Particle>;
@group(0) @binding(3) var<uniform> frequency: f32;
@group(0) @binding(4) var<uniform> amplitude: f32;

fn cellindex( cell:vec3u ) -> u32 {
  let size = 8u;
  return cell.x + (cell.y * size) + (cell.z * size * size);
}

@compute
@workgroup_size(8,8)

fn cs(@builtin(global_invocation_id) cell:vec3u)  {
  let i = cellindex( cell );
  var p = state[ i ];
  let t = frame * 0.02;
  let x = -1.1 + fract(t * frequency) * 2.2;
  let y = -0.5 + abs(sin(t * 3.14)) * amplitude;
  let mario_pos = vec2f(x, y);
  p.life -= 0.02;
  if (p.life <= 0.0 && fract(sin(frame + f32(i))) > 0.7)
  {
    p.pos = mario_pos;
    let r = fract(sin(f32(i) + frame));
    p.vel = vec2f(
      (r - 0.5) * 0.005,
      0.01 + r * 0.005
    );
    p.life = 1.0;
  }
  p.pos += p.vel;
  p.vel *= 0.92;
  state[i] = p;
}
