shader_type spatial;
render_mode cull_disabled, vertex_lighting, shadows_disabled;

uniform sampler2D grass_texture : source_color, filter_linear_mipmap;
uniform float wind_strength : hint_range(0.0, 0.15, 0.005) = 0.04;
uniform float wind_speed : hint_range(0.0, 5.0, 0.1) = 1.6;

void vertex() {
    float bend = clamp(VERTEX.y / 0.52, 0.0, 1.0);
    vec2 root_xz = MODEL_MATRIX[3].xz;
    float phase = TIME * wind_speed - dot(root_xz, vec2(0.7, 0.4));
    vec3 sway = vec3(0.9, 0.0, 0.4) * sin(phase) * wind_strength * bend;
    VERTEX += inverse(mat3(MODEL_MATRIX)) * sway;
}

void fragment() {
    vec4 grass = texture(grass_texture, UV);
    ALBEDO = grass.rgb;
    ALPHA = grass.a;
    ALPHA_SCISSOR_THRESHOLD = 0.5;
    SPECULAR = 0.0;
}