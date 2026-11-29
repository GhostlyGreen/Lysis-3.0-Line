
shader_type canvas_item;

uniform float start_angle = -0.25;
uniform float end_angle = 0.25;

uniform float inner_radius = 0.0;
uniform float outer_radius = 1.0;

void fragment() {
    vec2 uv = UV;

    // Position relative to flashlight origin
    // Positive Y points toward the flashlight direction
    vec2 dir = vec2(
        uv.x - 0.5,
        0.5 - uv.y
    );

    float radius = length(dir) * 2.0;

    // Angle measured relative to upward direction
    float angle = atan(dir.x, dir.y);

    // Radial clipping
    if (radius < inner_radius || radius > outer_radius) {
        discard;
    }

    // Angular clipping
    if (angle < start_angle || angle > end_angle) {
        discard;
    }

    COLOR = texture(TEXTURE, UV) * COLOR;
}
