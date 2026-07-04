#region Current Status
//calculate current status
var _onground = place_meeting(x,y+groundbuffer,oBlock);
var _onwall = place_meeting(x+1,y,oBlock) - place_meeting(x-1,y,oBlock);

#endregion

#region Inputs

//let's go! get inputs
var _key_left = keyboard_check(vk_left);
var _key_right = keyboard_check(vk_right);
var _key_jump = keyboard_check(vk_up);
var _key_jump_held = keyboard_check(vk_up);

#endregion

#region Horizontal Movement

// get move direction
var _dir = _key_right - _key_left;
// get horizontal speed (negative left, positive right)
hsp += _dir*accel;
// slow down character when no direction key is pressed
if (_dir == 0) { //no direction key held
	if (hsp < 0) { //going left
		hsp = min(hsp + decel,0);
	} else { //going right
		hsp = max(hsp - decel,0);
	}
}
hsp = clamp(hsp,-max_hsp,max_hsp); //set the max speed

//walljump
if (_onwall != 0) && (!_onground) && (!_onground) && (_key_jump) {
	//change hsp to opposite the wall, jump away from wall
	hsp = -_onwall * walljumpdistance;
	//change vsp to jump diff dist from ground
	vsp = jumpheight_wall;
}

#endregion

#region Vertical Movement
	//calculate vertical movement

//add gravity
var _grav_final = grav; //import grav value from create event
var _grav_max_final = grav_max; //import grav max val from create
if (_onwall != 0) {
	if (vsp > 0) { //if sliding down on that wall
		_grav_final = grav_wall; //slide slower than in the air
		_grav_max_final = grav_max_wall; //slide slower than in air
	}
} else {
	_grav_final = grav;
}

vsp += _grav_final;
vsp = clamp(vsp,jumpheight,_grav_max_final);

//ground jump

if (jumpbuffer > 0) { //checks if the jump buffer is greater than 0)
	jumpbuffer--; //reduces jumpbuffer var by 1 each step
	if (_key_jump) && (vsp > 0){ //jump key pressed, player not rising
		jumpbuffer = 0; //set jumpbuffer to 0, can't jump again
		vsp = jumpheight; //jump up
	}
}

if (_onground) jumpbuffer = 10;
//var jump height

if (vsp < 0) &&(!_key_jump_held) { //if going up and not holding jump
	vsp = max(vsp,jumpheight_min); //set jump height smaller
}

#endregion

#region Collisions

//horizontal collision
if (place_meeting(x+hsp,y,oBlock)) {
	var _x = round(x);
	var _pixel = sign(hsp);
	while (!place_meeting (_x+_pixel,y,oBlock)) _x += _pixel
	x = _x;
	hsp = 0;	
}


//vertical collisions

if (place_meeting(x,y+vsp,oBlock)) {
	var _y = round(y);
	var _pixel = sign(vsp);
	while (!place_meeting(x,_y+_pixel,oBlock)) _y += _pixel;
	y = _y;
	vsp = 0;
}

// commit to movement

x += hsp;
y += vsp;

#endregion

#region Sprites

image_speed = 1; //100% of anim speed
//if moving, orient sprite according to direction
if (hsp != 0) image_xscale = sign(hsp);
if (!_onground) { //if in air
	if (_onwall != 0) { //if in air, touching wall
		sprite_index = sPlayerWall;
		image_xscale = _onwall;
		
	} else { //if on ground
		sprite_index = sPlayerAir;
		image_speed = 0; //make still image
		image_index = (vsp > 0); //falling 1, everything else 0
	}
} else { //if on ground
	if (hsp != 0) {//if moving l or r
		sprite_index = sPlayerRun;
	} else { //standing stil
		sprite_index = sPlayer;
	}
}
#endregion

#region Restart on Enter
// delete before publishing
if (keyboard_check_pressed(vk_enter)) {
	game_restart();
}
#endregion
