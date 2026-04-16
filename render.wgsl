struct VertexInput {
  @location(0) pos: vec2f,
  @builtin(instance_index) instance: u32,
};

struct VertexOutput {
  // position normalized to pixel coordinates
  @builtin(position) pos:vec4f,
  // do not interpolate (aka flat)
  @location(0) @interpolate(flat) particle_center:vec2f,
  // normalized position in quad
  @location(1) uv:vec2f,
  @location(2) life: f32,
  @location(3) @interpolate(flat) head_instance: u32,
}

struct Particle {
  pos: vec2f,
  vel: vec2f,
  life: f32
};

@group(0) @binding(0) var<uniform> frame: f32;
@group(0) @binding(1) var<uniform> res:   vec2f;
@group(0) @binding(2) var<storage> state: array<Particle>;
@group(0) @binding(3) var sample: sampler;
@group(0) @binding(4) var texture: texture_2d<f32>;
@group(0) @binding(5) var head_texture: texture_2d<f32>;
@group(0) @binding(6) var<uniform> particle_size: f32;
@group(0) @binding(7) var<uniform> mario_pos: vec2f;

@vertex
fn vs( input: VertexInput ) ->  VertexOutput {
  let particle = state[input.instance];
  let is_head = input.instance == 0u;
  let particle_pos = select(particle.pos, mario_pos, is_head);
  let size = select(0.02 + (1.0 - particle.life) * particle_size, 0.08, is_head);
  let vertex = input.pos * size;
  let vtx_pos_out = vec4f(
    vertex.x + particle_pos.x,
    vertex.y + particle_pos.y,
    0, 1
  );
  let mario_uv = vec2f(input.pos.x * 0.5 + 0.5, 1.0 - (input.pos.y * 0.5 + 0.5));
  let out = VertexOutput(
    vtx_pos_out,
    particle.pos,
    mario_uv,
    particle.life,
    input.instance
  );
  return out;
}

@fragment
fn fs( vtx: VertexOutput ) -> @location(0) vec4f {
  let is_head = vtx.head_instance == 0u;
  let color = select(textureSample(texture, sample, vtx.uv), textureSample(head_texture, sample, vtx.uv), is_head);
  if (color.a < 0.1)
  {
    discard;
  }
  let alpha = select(color.a * vtx.life, color.a, is_head);
  return vec4f(color.rgb, alpha);
}