shader_type canvas_item;
render_mode unshaded;

// Use coordinates in the original artwork, independent of screen cropping.
uniform vec3 stage;
uniform vec3 light_phase;
uniform vec2 orb;
uniform bool indoors;
uniform bool veranda;
uniform float rain;
varying vec2 position_in_art;

void vertex() {
	position_in_art = (VERTEX-vec2(stage.x,0.0))/stage.yz;
}

void fragment() {
	vec3 day = COLOR.rgb;
	vec2 p = position_in_art;
	float morning = light_phase.x;
	float evening = light_phase.y;
	float night = light_phase.z;
	float luma = dot(day,vec3(0.25,0.65,0.10));
	float warm = smoothstep(0.09,0.34,day.r-day.b)*smoothstep(0.53,0.92,day.g);
	float forest = 1.0-smoothstep(0.37,0.66,p.y);
	float window = 1.0-smoothstep(0.133,0.15,length((p-vec2(0.535,0.31))*vec2(1.0,0.5)));
	float amber = smoothstep(0.01,0.16,day.r-day.g);
	float lamp = veranda ? mix(0.16,1.0,amber) : 0.6*amber;
	float lights = warm*forest*(indoors ? 1.0-window : lamp);
	vec3 evening_sky = vec3(1.0,0.49,0.26);
	vec3 dawn_sky = vec3(1.0,0.75,0.60);
	vec3 twilight = mix(dawn_sky,evening_sky,evening);
	vec3 sunlit = day*twilight+vec3(0.14,0.03,0.095)*luma;
	sunlit = mix(sunlit,twilight,0.42*forest*smoothstep(0.53,0.98,luma));
	vec3 scene = mix(day,sunlit,morning+evening);
	vec3 blue = day*vec3(0.095,0.20,0.34)+vec3(0.08,0.16,0.26)*luma*luma;
	blue += vec3(0.027,0.031,0.1)+forest*vec3(0.045,0.005,0.055);
	if (indoors) {
		blue = mix(day*vec3(0.53,0.34,0.39)+vec3(0.03,0.018,0.07),blue,window);
	}
	// Preserve the gold in lit windows and reflected light on the floor.
	blue = mix(blue,day*vec3(1.1,0.86,0.58),lights);
	blue += vec3(0.40,0.21,0.07)*smoothstep(0.86,1.0,luma)*(1.0-forest);
	scene = mix(scene,blue,night);
	vec2 d = (p-orb)*vec2(stage.y/stage.z,1.0);
	float radius = indoors ? 0.021 : 0.03;
	float r = length(d)/radius;
	float visibility = (1.0-0.91*rain)*(1.0-smoothstep(0.39,0.5,night)+smoothstep(0.5,0.77,night));
	// The sun shines through the canopy. Only the moon has surface relief.
	float moon = smoothstep(0.50,0.77,night);
	vec3 sun = vec3(1.0,0.97-0.18*evening,0.77-0.32*evening);
	vec3 disc = mix(sun,vec3(0.93,0.97,1.0),moon);
	if (r < 1.1 && moon > 0.0) {
		vec2 q = d/radius;
		float grain = sin(17.0*q.x+sin(7.0*q.y))*cos(21.0*q.y+sin(14.0*q.x));
		float sea = smoothstep(0.45,1.0,sin(5.3*q.x+2.6*q.y)*cos(3.2*q.y)+0.25*grain);
		float shade = 0.15*r*r+0.12*q.x+0.09*q.y+0.14*sea+grain*0.025;
		disc -= vec3(0.93,0.68,0.22)*moon*shade;
	}
	float leaves = smoothstep(0.18,0.7,luma);
	float rim = mix(0.78,0.95,moon);
	float shine = mix(0.54+0.4*leaves,1.0,moon);
	scene += visibility*(disc*0.38+vec3(0.35,0.11,0.0)*(1.0-moon))/(1.0+0.49*r*r);
	scene = mix(scene,disc,visibility*shine*(1.0-smoothstep(rim,1.04,r)));
	COLOR.rgb = mix(scene,scene*vec3(0.64,0.76,0.94),rain*(indoors ? window : 1.0));
}
