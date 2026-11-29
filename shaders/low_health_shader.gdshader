shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// 0 = sane, 1 = completely insane. Drive this from code.
uniform float intensity : hint_range(0.0, 1.0) = 0.0;

uniform float wobble_strength = 0.006;
uniform float aberration_strength = 0.012;
uniform float heartbeat_speed = 1.4;
uniform float glitch_amount : hint_range(0.0, 1.0) = 0.5;
uniform float grain_strength = 0.1;
uniform vec3 vignette_color : source_color = vec3(0.3, 0.0, 0.05);

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	float ins = intensity;
	float ins2 = ins * ins; // ramps in slowly at the start

	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float dist = length(centered);

	// Heartbeat: a "lub-dub" pulse, faster the more insane you are
	float p = fract(TIME * heartbeat_speed * (1.0 + ins * 0.8));
	float beat = smoothstep(0.0, 0.04, p) * exp(-p * 10.0)
	           + 0.6 * smoothstep(0.2, 0.24, p) * exp(-(p - 0.2) * 12.0);

	// Breathing zoom on each beat
	uv = 0.5 + (uv - 0.5) * (1.0 - beat * 0.015 * ins);

	// Wobble, stronger toward the edges
	vec2 wob = vec2(
		sin(uv.y * 18.0 + TIME * 2.0),
		cos(uv.x * 14.0 + TIME * 1.6)
	);
	uv += wob * wobble_strength * ins2 * (0.4 + dist * 2.0);

	// Glitch slices: a few random horizontal bands jump sideways
	float slice = floor(uv.y * 24.0);
	float tstep = floor(TIME * 8.0);
	float hit = step(1.0 - 0.12 * ins2 * glitch_amount, hash13(vec3(slice, tstep, 1.0)));
	uv.x += (hash13(vec3(slice, tstep, 7.0)) - 0.5) * 0.08 * hit;

	// Radial chromatic aberration, kicked by the heartbeat
	float ab = aberration_strength * ins * (0.3 + dist * 2.0) * (1.0 + beat);
	vec3 col;
	col.r = texture(screen_texture, uv + centered * ab).r;
	col.g = texture(screen_texture, uv).g;
	col.b = texture(screen_texture, uv - centered * ab).b;

	// Ghost double image drifting around
	vec2 ghost_off = vec2(sin(TIME * 0.7), cos(TIME * 0.9)) * 0.012 * ins;
	vec3 ghost = texture(screen_texture, uv + ghost_off).rgb;
	col = mix(col, ghost, 0.3 * ins2);

	// Desaturate and tint sickly green-blue
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(lum), ins * 0.55);
	col *= mix(vec3(1.0), vec3(0.85, 1.0, 0.95), ins);

	// Pulsing red vignette closing in
	float vig = smoothstep(0.3, 0.85, dist * (1.0 + ins * 0.9 + beat * 0.2 * ins));
	col = mix(col, vignette_color, vig * clamp(ins * 1.5, 0.0, 1.0));

	// Flickering grain
	vec2 cell = floor(FRAGCOORD.xy / 1.5);
	float t = mod(floor(TIME * 24.0), 1000.0);
	col += (hash13(vec3(cell, t)) - 0.5) * grain_strength * ins;

	COLOR = vec4(col, 1.0);
}