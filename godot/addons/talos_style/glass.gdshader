shader_type canvas_item;
// Glass: what is behind, blurred, richer and darker; over it a dark tint, a sheen from the top left, and a bright rim.
// The rectangle that it is drawn on is larger than the panel, for the shadow.
#include "glass_values.gdshaderinc"

uniform sampler2D behind : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 size = vec2(100.0);
uniform float radius = 20.0;
uniform bool plain = false;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float edge(vec2 p) {
	vec2 q = abs(p - size * 0.5) - size * 0.5 + radius;
	return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
}

vec3 over(vec3 below, vec4 above) {
	return mix(below, above.rgb, above.a);
}

void fragment() {
	float d = edge(at), pixel = fwidth(at.x);
	vec4 colour = TINT_PLAIN;
	if (!plain) {
		// Forty places in a spiral, each from a smaller copy of the view, come close to a Gaussian blur.
		float turn = 6.2831853 * fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		float reach = BLUR / pixel, lod = max(log2(reach * 0.32), 0.0);
		vec3 sum = vec3(0.0);
		float weights = 0.0;
		for (int i = 0; i < 40; i++) {
			float far = sqrt((float(i) + 0.5) / 40.0) * 2.4, angle = float(i) * 2.3999632 + turn * 0.12;
			float weight = exp(-0.5 * far * far);
			sum += weight * textureLod(behind, SCREEN_UV + vec2(cos(angle), sin(angle)) * far * reach * SCREEN_PIXEL_SIZE, lod).rgb;
			weights += weight;
		}
		vec3 view = sum / weights;
		view = max(mix(vec3(dot(view, vec3(0.213, 0.715, 0.072))), view, SATURATE), 0.0) * BRIGHTNESS;
		colour = vec4(over(view, TINT), 1.0);
	}
	// The sheen, along the same line as a CSS gradient.
	float angle = radians(SHEEN_ANGLE);
	vec2 way = vec2(sin(angle), -cos(angle));
	float along = dot(at - size * 0.5, way) / (abs(size.x * way.x) + abs(size.y * way.y)) + 0.5;
	vec4 sheen = along < SHEEN_MIDDLE ? mix(SHEEN_A, SHEEN_B, along / SHEEN_MIDDLE) : mix(SHEEN_B, SHEEN_C, (along - SHEEN_MIDDLE) / (1.0 - SHEEN_MIDDLE));
	colour.rgb = over(colour.rgb, sheen);
	// The outline, one unit wide, and the light on the rim inside it.
	float inside = clamp(0.5 - d / pixel, 0.0, 1.0);
	float outline = inside * clamp(0.5 + (d + 1.0) / pixel, 0.0, 1.0);
	float second = clamp(0.5 - (d + 1.0) / pixel, 0.0, 1.0) * clamp(0.5 + (d + 2.0) / pixel, 0.0, 1.0);
	float top = clamp(0.5 - (d + 1.0) / pixel, 0.0, 1.0) * clamp(0.5 + (edge(at - vec2(0.0, 1.0)) + 1.0) / pixel, 0.0, 1.0);
	colour.rgb = over(colour.rgb, vec4(LINE.rgb, LINE.a * outline));
	colour.rgb = over(colour.rgb, vec4(RIM.rgb, RIM.a * second));
	colour.rgb = over(colour.rgb, vec4(RIM_TOP.rgb, RIM_TOP.a * top));
	// The shadow outside.
	float shade = SHADE.a * (1.0 - smoothstep(-SHADE_SIZE, SHADE_SIZE, edge(at - vec2(0.0, SHADE_DOWN)))) * (1.0 - inside);
	float alpha = colour.a * inside + shade;
	COLOR = vec4((colour.rgb * colour.a * inside + SHADE.rgb * shade) / max(alpha, 0.0001), alpha * COLOR.a);
}
