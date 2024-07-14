package sbx;

import h2d.Scene;

class UpdateableScene extends h2d.Scene {
	public function init() {
	}

	public function createTextAt(x : Int, y : Int, message : String) : h2d.Text {
		var readout = new h2d.Text(hxd.res.DefaultFont.get(), this);
		readout.text = message;
		readout.scale(2);
		readout.x = x;
		readout.y = y;
		return readout;
	}

	public function update(dt:Float) {
	}
}
 