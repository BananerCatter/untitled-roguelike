// This shader will be used to test out enchantment effects for weapon and item sprites
// woaw
shader_type canvas_item;
uniform sampler2D noise: repeat_enable;
uniform sampler2D overlay_texture: repeat_enable;
uniform float zoom : hint_range(1.0,10.0, 0.1) = 7.0;
uniform float move_speed : hint_range(0.0, 5.0, 0.1) =0.2; 
uniform float transparency : hint_range(1.0, 100.0) = 60.0;


void fragment() {
	vec4 base_color = texture(TEXTURE,UV);
	
	float offset_x = sin(TIME*move_speed*1.3 + sin(TIME*move_speed*0.7));
	float offset_y = cos(TIME*move_speed*0.9 + cos(TIME*move_speed*0.5));

	vec2 zoomed_uv = (UV-0.5) / zoom +0.5 +vec2(offset_x,offset_y);
	
	vec4 overlay_color = texture(overlay_texture,zoomed_uv);
	
	float transparency_factor = clamp(transparency/100.0, 0.0,1.0);
	
	float overlay_blend_factor = (base_color.a>0.0) ? (transparency_factor*overlay_color.a) : 0.0;
	
	COLOR = mix(base_color,overlay_color,overlay_blend_factor);
	//COLOR.g/=2.0;
	//COLOR.r/=1.25;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
