package sbx;
import Assertion.*;
import sbx.UpdateableScene;
import sbx.GridX;

class Grid {
	public var cell_size : TwoDimensions;
	public var tile_size : TwoDimensions;
	public var offset : TileCoords;
	public var tilePixels : TwoDimensions;
	public var cells : Array<TileId>;
	public var name : String;
	var texture : h2d.Tile;
	public var group : h2d.TileGroup;
	public var blank : Int;
	var num_cells : Int;

	public inline function new(cell_size : TwoDimensions, tile_size : TwoDimensions) {
		this.cell_size = cell_size;
		this.tile_size = tile_size;
		num_cells = cell_size.width * cell_size.height;
		blank = tile_size.width * tile_size.height;
		offset = {x: 0, y: 0};
		tilePixels = {width: 16, height: 16};
		cells = new Array<Int>();
		cells[num_cells - 1] = 0;
		for (index in 0...num_cells) {
			cells[index] = blank;
		}
	}
	public inline function set_texture_from_grid(from : Grid) : Grid {
		this.group = from.group;
		this.texture = from.texture;
		this.offset = {x: 0, y: 0};
		return this;
	}
	public inline function set_texture(texture : h2d.Tile, s2d : UpdateableScene) {
		this.group = new h2d.TileGroup(texture, s2d);
		this.texture = texture;
		return this;
	}

	public inline function pen(x : TileX, y: TileY): TileIndex {
		return (y * tile_size.width) + x;
	}

	public inline function cell_index(x:TileX, y:TileY) : TileIndex {
		return raw_cell_index(x - offset.x, y - offset.y);
	}

	public inline function raw_cell_index(x : TileX, y : TileY) : TileIndex {
		var index = (y * cell_size.width) + x;
		assert((index >= 0) && (index < num_cells));
		return index;
	}

	public inline function set_cell(x : TileX, y : TileY, tileid : TileId) : Grid {
		var index = raw_cell_index(x - offset.x, y - offset.y);
		cells[index] = tileid;
		return this;
	}

	public inline function raw_set_cell(x : TileX, y : TileY, tileid : TileId) : Grid {
		var index = cell_index(x, y);
		cells[index] = tileid;
		return this;
	}

	public inline function safe_get_cell(x:TileX, y:TileY):TileId {
		// like get_cell, but returns blank for out-of-bounds access
		var real_x = x - offset.x;
		var real_y = y - offset.y;
		if (real_x < 0) {
			return blank;
		}
		if (real_x >= cell_size.width) {
			return blank;
		}
		if (real_y < 0) {
			return blank;
		}
		if (real_y >= cell_size.height ) {
			return blank;
		}
		var index = raw_cell_index(real_x, real_y);
		return cells[index];
	}

	public inline function get_cell(x : TileX, y : TileY) : TileId {
		var index = cell_index(x - offset.x, y - offset.y);
		return cells[index];
	}

	public inline function raw_get_cell(x : TileX, y : TileY) : TileId {
		var index = cell_index(x, y);
		return cells[index];
	}

	public inline function set_offset(x : TileX, y : TileY) : Grid {
		offset.x = x;
		offset.y = y;
		return this;
	}
	public inline function top():TileY {
		return offset.y;
	}
	public inline function left():TileX {
		return offset.x;
	}
	public inline function right():TileX {
		return offset.x + cell_size.width;
	}
	public inline function bottom():TileY {
		return offset.y + cell_size.height;
	}
	public function redraw(target : Grid, target_offset : TileCoords) {
		group.clear();
		var current_tile_id : Int;
		var tile : h2d.Tile;
		current_tile_id = cells[0] + 1;
		tile = texture.sub(0, 0, tilePixels.width, tilePixels.height);
		for (idx => pos in new GridOverlapIterator(this, target)) {
			var this_index = this.cell_index(pos.x, pos.y);
			var target_index = target.cell_index(pos.x, pos.y);
			if(cells[this_index] != blank) {
				if (cells[this_index] != current_tile_id) {
					//trace("change_tile: " + cells[this_index]);
					current_tile_id = cells[this_index];
					//trace("c(" + current_tile_id + ") d(" + dimensions.width + "," + dimensions.height + ") " + (current_tile_id % tile_dimensions.width) + ", " + Std.int(current_tile_id / tile_dimensions.width));
					tile = texture.sub(
						(current_tile_id % tile_size.width) * (tilePixels.width + 1),
						Std.int(current_tile_id / tile_size.width) * (tilePixels.height + 1),
						tilePixels.width, tilePixels.height
					);
					tile.scaleToSize(tilePixels.width * 2, tilePixels.height * 2);
				}
				group.add((pos.x - target_offset.x) * tilePixels.width * 2, (pos.y - target_offset.y) * tilePixels.height * 2, tile);
			}
		}
	}
}
