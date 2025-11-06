shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D Noise_param1 : repeat_enable;
uniform sampler2D Noise_param2 : repeat_enable;
uniform vec4 ColorParameter : source_color = vec4(1.000000, 1.000000, 1.000000, 1.000000);
uniform float Alpha = 1.0;
uniform float scroll_speed_noise1 : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform float scroll_speed_noise2 : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform vec2 direction_noise1 = vec2(0.5,0.5);
uniform vec2 direction_noise2 = vec2(0.5,0.5);

void vertex(){
}

void fragment() {
	vec2 move1 = direction_noise1 * TIME * scroll_speed_noise1;
	vec2 move2 = direction_noise2 * TIME * scroll_speed_noise2;

	vec4 n_out3p0;
// Texture2D:3
	n_out3p0 = texture(Noise_param1, UV + move1);
	float n_out3p4 = n_out3p0.a;


	vec4 n_out10p0;
// Texture2D:10
	n_out10p0 = texture(Noise_param2, UV + move2);
	float n_out10p4 = n_out10p0.a;


// VectorOp:12
	vec3 n_out12p0 = vec3(n_out3p0.xyz) * vec3(n_out10p0.xyz);


// ColorParameter:4
	vec4 n_out4p0 = ColorParameter;


// VectorOp:6
	vec3 n_out6p0 = n_out12p0 * vec3(n_out4p0.xyz);


// FloatOp:7
	float n_out7p0 = n_out3p4 * n_out10p4;


// FloatParameter:8
	float n_out8p0 = Alpha;


// FloatOp:11
	float n_out11p0 = n_out7p0 * n_out8p0;


// Output:0
	COLOR.rgb = n_out6p0;
	COLOR.a = n_out11p0;


}
