package scene;

import h3d.shader.AmbientLight;
//import hl.types.ArrayBytes.ArrayF32;
import haxe.io.Int32Array;
import tweenxcore.structure.TimelineSearchResult;
import hxd.Key;
import hxd.Res;
import h2d.Bitmap;
import Assertion.*;

import sbx.GridX;
import sbx.GridXTests;

import h2d.SpriteBatch;
import sbx.UpdateableScene;


//class TileCoord {}

//typedef TiledMapData = {
//layers:Array<{ data:Array<Int>}>,
//	tilewidth:Int,
//	tileheight:Int,
//	width:Int,
//	height:Int
//};

// Hierarchy:
// Cell (A tile index value, with positionality)
// Grid (A 2d Area of Cells with 0, 0 as the upper left corner)
// Stack (Array of Grids, 0 is bottom.  All Grids in a Stack are the same Dimensions)

class TileGrid {
	var texture : h2d.Tile;
	var width : Int;
	var height : Int;
	var tiles_wide : Int;
	var tiles_high : Int;
	var texture_tiles_wide : Int;
	var texture_tiles_high : Int;
	public var tiles : Array<Int>;
	var s2d : sbx.UpdateableScene;
	var group : h2d.TileGroup;
	public var pen:TilePen;

	public function new(texture : h2d.Tile, s2d : UpdateableScene, tiles_wide : Int, tiles_high : Int, texture_tiles_wide : Int, texture_tiles_high : Int) {
		this.texture = texture;
		this.s2d = s2d;
		// 968x526 
		// 57x31
		this.texture_tiles_wide = texture_tiles_wide;
		this.texture_tiles_high = texture_tiles_high;
		this.tiles_wide = tiles_wide;
		this.tiles_high = tiles_high;
		group = new h2d.TileGroup(texture, s2d);
		tiles = new Array<Int>();
		for (idx => pos in new GridIterator(tiles_wide, tiles_high)) {
			tiles[idx] = 0;
		}
		var tile = Res.roguelikeSheet_transparent.toTile();
		pen = new TilePen(tile, this.s2d, 57);

	}
	public function redraw(){
		pen.group.clear();
		var current_tile_id : Int;

		current_tile_id = tiles[0] + 1;

		for (idx => pos in new GridIterator(tiles_wide, tiles_high)) {
			if(tiles[idx] != current_tile_id) {
				current_tile_id = tiles[idx];
				pen.setNozzleId(current_tile_id);
			}
			pen.drawAt(pos.x, pos.y);
		}

		return group;
	}
}

class  TilePen {
	var texture : h2d.Tile;
	var tile : h2d.Tile;
	var num_tiles_wide = 16;
	var num_tiles_high = 16;
	var tile_width = 32;
	var tile_height = 32;
	var tiles_wide:Int;
	var tx = 0;
	var ty = 0;
	public var group : h2d.TileGroup;
	var s2d : sbx.UpdateableScene;

	public function new(texture : h2d.Tile, s2d : sbx.UpdateableScene, tiles_wide) {
		this.texture = texture;
		this.s2d = s2d;
		this.group = new h2d.TileGroup(texture, s2d);
		this.tiles_wide = tiles_wide;
	}
	public function setTileDimensions(num_tiles_wide : Int, num_tiles_high : Int) {
		this.num_tiles_wide = num_tiles_wide;
		this.num_tiles_high = num_tiles_high;
		return this;
	}
	public function setNozzle(tx : Int, ty : Int) {
		tile = texture.sub(tx * (num_tiles_wide + 1), ty * (num_tiles_high + 1), num_tiles_wide, num_tiles_high);
		tile.scaleToSize(tile_width, tile_height);
		return this;
	}
	public function setNozzleId(index : Int) {
		var tx = index % num_tiles_wide;
		var ty = Std.int(index / tiles_wide);
		return setNozzle(tx, ty);
	}
	public function drawAt(x, y) {
		group.add(x * tile_width, y * tile_height, tile);
		return this;
	}
}

class TriGridPen {
	// Draws rectangles of tiles defined by a 3x3 tileset
	var tile_x : Int;
	var tile_y : Int;
	var s2d : sbx.UpdateableScene;
	var tile : h2d.Tile;
	public function new(s2d : sbx.UpdateableScene, tile : h2d.Tile, x : Int, y : Int) {
		tile_x = x;
		tile_y = y;
		this.s2d = s2d;
		this.tile = tile;
	}
	public function draw(x : Int, y : Int, width : Int, height : Int) {
		var tile = Res.roguelikeSheet_transparent.toTile();
		var pen = new TilePen(tile, this.s2d, 57);
		pen.setNozzle(tile_x, tile_y);
		if((width > 2) && (height > 2)) {
			for (ty in 1...height)
				for (tx in 1...width)
					pen.drawAt(x + tx, y + ty);
		}

		if(width > 2){
			pen.setNozzle(tile_x, tile_y - 1);
			for (tx in 1...width)
				pen.drawAt(x + tx, y);
			pen.setNozzle(tile_x, tile_y + 1);
			for (tx in 1...width)
				pen.drawAt(x + tx, y + height);
		}

		if(height > 2){
			pen.setNozzle(tile_x - 1, tile_y);
			for (ty in 1...height)
				pen.drawAt(x, y + ty);
			pen.setNozzle(tile_x + 1, tile_y);
			for (ty in 1...height)
				pen.drawAt(x + width, y + ty);
		}
		pen.setNozzle(tile_x - 1, tile_y - 1);
		pen.drawAt(x, y);

		pen.setNozzle(tile_x + 1, tile_y - 1);
		pen.drawAt(x + width, y);
	
		pen.setNozzle(tile_x - 1, tile_y + 1);
		pen.drawAt(x, y + height);
	
		pen.setNozzle(tile_x + 1, tile_y + 1);
		pen.drawAt(x + width, y + height);

	}
}


class TileScene extends UpdateableScene {
	var graphic : h2d.Graphics;
	public var bitmap : h2d.Bitmap;
	var grid : TileGrid;
	var grid2 : TileGrid;
	var timer: Int;
	var gridpos : GridIterator;
	override function update(dt:Float) {
		timer++;
	/*	if(timer < 20)
			return;
	*/
			timer = 0;
		grid.pen.group.rotation += 0.6 * dt;

		for (idx => pos in new GridIterator(40, 40)) {
			grid.tiles[idx] = Std.int(Math.random() * (57*31));
		}
	
		grid.redraw();
	}
	override function init() {
		var tests = new GridXTests();

		gridpos = new GridIterator(57, 31);
		var tile = Res.roguelikeSheet_transparent.toTile();

		grid = new TileGrid(tile, this, 40, 40, 57, 31);
		/*var screenfill = new h2d.Graphics(this);
		screenfill.beginFill(0xFF000000);

		screenfill.drawRect(0, 0, 4000, 4000);
		screenfill.endFill();
*/
		for (idx => pos in new GridIterator(40, 40)) {
			grid.tiles[idx] = (57 * 2 ) + 6;
		}
		grid.redraw();
	}
	function old_old_init() {
		var tile = Res.roguelikeSheet_transparent.toTile();
		var pools = new TriGridPen(this, tile, 3, 1);
		var flowers = new TriGridPen(this, tile, 3, 7);
		var purple_patch = new TriGridPen(this, tile, 3, 22);
		var green_patch = new TriGridPen(this, tile, 3, 16);

		var light_brown_ground = new TriGridPen(this, tile, 1, 26);

		pools.draw(6, 6, 20, 5);
		flowers.draw(10, 10, 6, 6);

		purple_patch.draw(12, 12, 5, 5);
		purple_patch.draw(18, 12, 5, 5);
		purple_patch.draw(12, 19, 5, 5);
		purple_patch.draw(18, 19, 5, 5);
		purple_patch.draw(12, 3, 5, 5);
		purple_patch.draw(18, 3, 5, 5);

		green_patch.draw(12, 12, 3, 3);
		green_patch.draw(17, 17, 3, 3);
		green_patch.draw(4, 4, 3, 3);
		green_patch.draw(12, 40, 3, 3);
		green_patch.draw(8, 4, 3, 3);

		light_brown_ground.draw(16, 4, 4, 4);

		var pen = new TilePen(tile, this, 57);
		pen.setNozzle(0, 0);
		pen.drawAt(0, 0);
		
	}
	function old_init() {
		var tile = Res.roguelikeSheet_transparent.toTile();
		var group = new h2d.TileGroup(tile, this);

		var tw = 16;
		var th = 16;
		var mw = 500;
		var mh = 500;

		// make sub tiles from tile
		var tiles = [
			for (y in 0...Std.int(tile.height / th))
				
				for (x in 0...Std.int(tile.width / tw))
					tile.sub(x * (tw + 1), y * (th + 1), tw, th)
			
		];
		return;
		for (mytile in tiles) {
			mytile.scaleToSize(32, 32);
		}
		
		group.add(0, 0, tiles[0]);
		group.add(32, 32, tiles[0]);
		group.add(0, 32, tiles[0]);
		group.add(32, 0, tiles[0]);

		group.add(32 * 2, 0, tiles[2]);
		group.add(32 * 3, 0, tiles[3]);
		group.add(32 * 4, 0, tiles[4]);

		group.add(150, 150, tiles[2]);
		group.add(250, 250, tiles[1]);
		group.add(450, 450, tiles[200]);
		group.add(0, 0, tiles[200]);

	}
}


// parse Tiled json file
//var mapData:TiledMapData = haxe.Json.parse(hxd.Res.tiles_json.entry.getText());

typedef TiledMapData = {
	layers:Array<{ data:Array<Int>}>,
	tilewidth:Int,
	tileheight:Int,
	width:Int,
	height:Int
};
