shader_type canvas_item;

uniform vec2 offset = vec2(6.0, 6.0);
uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.55);
uniform float blur_radius : hint_range(0.0, 10.0) = 2.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 src = texture(TEXTURE, UV);
	vec2 base_uv = UV - offset * TEXTURE_PIXEL_SIZE;
	
	float caster = 0.0;
	float total_weight = 0.0;
	
	// 5x5 Gaussian-weighted blur loop
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			vec2 sample_offset = vec2(float(x), float(y)) * blur_radius * TEXTURE_PIXEL_SIZE;
			vec2 sample_uv = base_uv + sample_offset;
			
			// Gaussian weight approximation
			float weight = exp(-float(x * x + y * y) / 2.0);
			total_weight += weight;
			
			if (sample_uv.x >= 0.0 && sample_uv.x <= 1.0 && sample_uv.y >= 0.0 && sample_uv.y <= 1.0) {
				caster += texture(TEXTURE, sample_uv).a * weight;
			}
		}
	}
	
	caster /= total_weight;
	
	vec4 shadow = vec4(shadow_color.rgb, shadow_color.a * caster);
	vec4 sprite = src * tint;
	
	COLOR = mix(shadow, sprite, sprite.a);
	COLOR.a = max(sprite.a, shadow.a);
}
