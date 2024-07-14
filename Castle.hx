import h2d.Anim;
import h2d.Bitmap;
import h2d.Sprite;
import h2d.Text;
import h2d.Tile;
import hxd.Res;
import hxd.res.Font;

class Castle {
  var graphic : h2d.Graphics;
  public var bitmap : h2d.Bitmap;

  public function new(s2d, castle_x, castle_y) {
    var tile = Res.castle_beige.toTile();
	  bitmap = new Bitmap(tile, s2d);
    bitmap.x = castle_x;
    bitmap.y = castle_y;
  }
}
 