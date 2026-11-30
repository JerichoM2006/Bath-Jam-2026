shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// 0 = nothing, 1 = total corruption, smooth fade to end_color at the end.
uniform float intensity : hint_range(0.0, 1.0) = 0.0;

uniform float slice_count = 28.0;
uniform float block_size = 18.0;
uniform float split_strength = 0.04;
uniform float glitch_fps = 14.0;
uniform vec4 end_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	float ins = intensity;
	float ins2 = ins * ins;

	float t = floor(TIME * glitch_fps * (1.0 + ins * 2.0));

	vec2 uv = SCREEN_UV;

	// Horizontal slice displacement
	float slice = floor(uv.y * slice_count);
	float slice_hit = step(1.0 - 0.7 * ins, hash21(vec2(slice, t)));
	uv.x += (hash21(vec2(slice, t + 13.0)) - 0.5) * 0.35 * ins * slice_hit;

	// Block displacement
	vec2 block = floor(uv * res / (block_size * (1.5 - ins)));
	float block_hit = step(1.0 - 0.25 * ins2, hash21(block + t));
	uv += (vec2(hash21(block + t + 3.0), hash21(block + t + 7.0)) - 0.5) * 0.2 * block_hit;

	// Vertical tearing
	float tear = step(0.92, hash11(t + 5.0)) * ins2;
	uv.y = fract(uv.y + tear * 0.15 * hash11(t + 9.0));

	// Pixel-level static: shifts where each pixel samples from,
	// so it looks noisy without changing brightness
	vec2 grain = floor(SCREEN_UV * res / 2.0);
	vec2 jitter = vec2(hash21(grain + t), hash21(grain + t + 5.0)) - 0.5;
	uv += jitter * 0.03 * ins2;

	// RGB channel split
	float split = split_strength * ins * (0.4 + slice_hit * 2.5);
	vec2 split_dir = vec2(1.0, (hash11(t + 21.0) - 0.5) * 0.6);
	vec3 col;
	col.r = texture(screen_texture, uv + split_dir * split).r;
	col.g = texture(screen_texture, uv).g;
	col.b = texture(screen_texture, uv - split_dir * split).b;

	// Posterize at high intensity
	float levels = mix(256.0, 6.0, smoothstep(0.6, 1.0, ins));
	col = floor(col * levels) / levels;

	// Smooth one-way fade to the end color (no flicker)
	float fade = smoothstep(0.85, 1.0, ins);
	col = mix(col, end_color.rgb, fade);

	COLOR = vec4(col, 1.0);
}