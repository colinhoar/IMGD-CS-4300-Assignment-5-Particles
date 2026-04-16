import { default as gulls } from './gulls.js'

const sg = await gulls.init(),
      render_shader  = await gulls.import( './render.wgsl' ),
      compute_shader = await gulls.import( './compute.wgsl' )

const NUM_PARTICLES = 256,
      NUM_PROPERTIES = 5,
      state = new Float32Array( NUM_PARTICLES * NUM_PROPERTIES )

for(let i = 0; i < NUM_PARTICLES * NUM_PROPERTIES; i+= NUM_PROPERTIES)
{
  state[i] = -2
  state[i + 1] = -2
  state[i + 2] = 0
  state[i + 3] = Math.random()
  state[i + 4] = Math.random()
}

const state_b = sg.buffer( state ),
      frame_u = sg.uniform( 0 ),
      res_u   = sg.uniform([ sg.width, sg.height ])

const particle_size = document.querySelector('#particle_size');
let particle_size_u = sg.uniform(particle_size.value);
let mario_pos_u = sg.uniform([0,0]);

const render = await sg.render({
  shader: render_shader,
  data: [
    frame_u,
    res_u,
    state_b,
    sg.sampler(),
    await sg.image('./smoke_effect.png'),
    await sg.image('./mario.png'),
    particle_size_u,
    mario_pos_u,
  ],
  onframe()
  {
    frame_u.value++

    const t = frame_u.value * 0.02;
    const freq = frequency_u.value;
    const amp = amplitude_u.value;
    const x = -1.1 + ((t * freq) % 1.0) * 2.2;
    const y = -0.5 + Math.abs(Math.sin(t * 3.14)) * amp;
    mario_pos_u.value = [x, y];
  },
  count: NUM_PARTICLES,
  blend: true,
})

particle_size.oninput = () => particle_size_u.value = particle_size.value;

const dc = Math.ceil( NUM_PARTICLES / 64 )
const frequency = document.querySelector('#frequency');
let frequency_u = sg.uniform(frequency.value);
const amplitude = document.querySelector('#amplitude');
let amplitude_u = sg.uniform(amplitude.value);

const compute = sg.compute({
  shader: compute_shader,
  data:[
    frame_u,
    res_u,
    state_b,
    frequency_u,
    amplitude_u
  ],
  dispatchCount: [ dc, dc, 1 ] ,
})

frequency.oninput = () => frequency_u.value = frequency.value;
amplitude.oninput = () => amplitude_u.value = amplitude.value;

sg.run(compute, render)
