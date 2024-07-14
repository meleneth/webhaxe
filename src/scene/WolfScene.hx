package scene;

import h2d.Anim;
import h2d.Bitmap;
import h2d.Sprite;
import h2d.Text;
import h2d.Tile;
import hxd.Res;
import hxd.res.Font;

import sbx.Stock;
import sbx.UpdateableScene;

class WolfScene extends UpdateableScene {
	static var RW = 100;
	static var RH = 30;

	var rrect:h2d.Graphics;
	var line:h2d.Graphics;
	var animation:h2d.Anim;
	var tf:h2d.Text;

	override function init() {
		var size = RW - RH;
		var k = 10;
		tf = new h2d.Text(hxd.res.DefaultFont.get(), this);
		tf.text = "Hello World !\nexterminate";

		var tiles = new Array<Tile>();
		var frame = Res.wolfWalk.get("frame0000");
		tiles.push(frame);
		tiles.push(Res.wolfWalk.get("frame0001"));
		tiles.push(Res.wolfWalk.get("frame0002"));
		tiles.push(Res.wolfWalk.get("frame0003"));
		tiles.push(Res.wolfWalk.get("frame0004"));
		tiles.push(Res.wolfWalk.get("frame0005"));
		tiles.push(Res.wolfWalk.get("frame0006"));
		tiles.push(Res.wolfWalk.get("frame0007"));
		animation = new Anim(tiles, 8, this);
		animation.play(tiles);
		animation.setScale(3.5);
		animation.x = 200;
		animation.y = 200;
		var castle = new Castle(this, 300, 300);
		var castle2 = new Castle(this, 600, 300);
		var castle3 = new Castle(this, 900, 300);
		castle3.bitmap.color.set(0, 1, 0);

		rrect = new h2d.Graphics(this);

		rrect.beginFill(0xFFFFFFFF);
		for (i in 0...k + 1) {
			var a = Math.PI * i / k - Math.PI / 2;
			rrect.lineTo(size + RH * Math.cos(a), RH * Math.sin(a));
		}
		for (i in 0...k + 1) {
			var a = Math.PI * i / k + Math.PI / 2;
			rrect.lineTo(-size + RH * Math.cos(a), RH * Math.sin(a));
		}
		rrect.endFill();

		rrect.x = this.width >> 1;
		rrect.y = this.height >> 1;
		rrect.rotation = Math.PI / 3;

		var line2 = new h2d.Graphics(this);
		line2.beginFill(0xFFFF00FF);
		line2.drawRect(0, -0.5, 200, 1);
		line2.endFill();
		line2.x = 300;
		line2.y = 300;

		line = new h2d.Graphics(this);
		line.beginFill(0xFFFFFFFF);
		line.drawRect(0, -0.5, 100, 1);
		line.endFill();

	}

	function mapCol(dist:h2d.col.Point->Float, scale = 1.) {
		var pt = new h2d.col.Point();
		var bmp = hxd.Pixels.alloc(this.width, this.height, BGRA);
		for (x in 0...bmp.width)
			for (y in 0...bmp.height) {
				pt.x = x + 0.5;
				pt.y = y + 0.5;
				var d = dist(pt);
				if (d < 0) {
					var c = Std.int(-d * scale * 4 + 0x20);
					if (c > 0xFF)
						c = 0xFF;
					bmp.setPixel(x, y, 0xFF000000 | (c << 16));
				} else {
					var c = Std.int(d * scale);
					if (c > 0xFF)
						c = 0xFF;
					bmp.setPixel(x, y, 0xFF000000 | c);
				}
			}
		var view = new h2d.Bitmap(h2d.Tile.fromPixels(bmp));
		view.alpha = 0.5;
		this.addChildAt(view, 0);
		bmp.dispose();
	}

	override function update(dt:Float) {
		var px = this.mouseX;
		var py = this.mouseY;

		tf.text = '${dt}';
		animation.rotation += 0.6 * dt;
		animation.x = animation.x + 3;
		if (animation.x > 800)
			animation.x = 50;

		var r = new h2d.col.RoundRect(rrect.x, rrect.y, RW * 2, RH * 2, rrect.rotation);
		var pt = new h2d.col.Point(px, py);

		rrect.rotation += 0.002;
		rrect.color.set(0, 0, 1);

		line.x = px;
		line.y = py;
		var n = r.getNormalAt(pt);
		line.rotation = Math.atan2(n.y, n.x);

		if (r.inside(pt))
			rrect.color.set(0, 1, 0);
	}

}
 