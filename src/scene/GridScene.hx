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
import sbx.Grid;
import sbx.GridProjector;
import sbx.NeighborReport;

import h2d.SpriteBatch;
import sbx.UpdateableScene;

class ScrollableTileMap {
	var tiles_size : TwoDimensions;
	var pixels_size : TwoDimensions;
	var tile_render_size: TwoDimensions;
	var tiles : h2d.Tile;
	public function new(tiles : h2d.Tile) {
		this.tiles = tiles;
		this.tiles_size = {width: 57, height: 31};
		this.pixels_size = {width: 16 * 20, height: 16 * 20};
		this.tile_render_size = {width: 20, height: 20};
	}
}

class GridObjectEditor {

}

class GridScene extends UpdateableScene {
	var timer:Int;
	/*
	var graphic : h2d.Graphics;
	public var bitmap : h2d.Bitmap;
	var grid : TileGrid;
	var grid2 : TileGrid;
	var gridpos : GridIterator;
*/
	override function update(dt:Float) {
		timer++;
		/*
		grid.pen.group.rotation += 0.6 * dt;

		for (idx => pos in new GridIterator(40, 40)) {
			grid.tiles[idx] = Std.int(Math.random() * (57*31));
		}
		grid.redraw();
		*/
	}
	
	override function init() {
		var tests = new GridXTests();
		trace("GridScene checking in");
		var roguelike_tiles = Res.roguelikeSheet_transparent.toTile();

		var source_grid = new Grid({width: 57, height: 31}, {width: 57, height: 31});
		var i : Int = 0;
		for (idx => pos in new GridIterator(57, 31)) {
			source_grid.cells[idx] = i;
			i++;
		}
		source_grid.set_texture(roguelike_tiles, this);
		var render_grid = new Grid({width: 40, height: 10}, {width: 57, height: 31}).set_offset(3, 15);
		trace("source_grid.redraw()");
		source_grid.redraw(render_grid, render_grid.offset);
		source_grid.group.setPosition(0, 400);

		var world = new Grid({width: 12, height: 12}, {width: 57, height: 31});
		world.set_texture(roguelike_tiles, this);
		var pen:TileIndex = source_grid.pen(3, 1);
		for (idx => pos in new GridIterator(12, 12)) {
			world.cells[idx] = pen;
		}

		pen = source_grid.pen(8, 10);
		for (idx => pos in new GridIterator(12, 6)) {
			world.cells[idx + (6 * 12)] = pen;
		}
		var world_render_grid = new Grid({width: 12, height: 12}, {width: 57, height: 31});
		trace("world.redraw()");
		world.redraw(world_render_grid, world_render_grid.offset);

		var slide = new Grid({width: 7, height: 7}, {width: 57, height: 31});
		for(i in 1...5) {
			slide.cells[slide.cell_index(i, 3)] = slide.pen(3, 1);
			slide.cells[slide.cell_index(3, i)] = slide.pen(3, 1);
		}

		slide.set_texture(roguelike_tiles, this);
		slide.redraw(slide, slide.offset);
		slide.group.setPosition(600, 50);

		var screen = new Grid({width: 7, height: 7}, {width: 57, height: 31});
		screen.set_texture(roguelike_tiles, this);
		var projector = new GridProjector(screen);
		projector.add_3x3_grid(3, 1);
		projector.add_3x3_inner_2x2(3, 1, 0, 1);
		projector.project(slide, screen);

		var report = new NeighborReport(slide.blank);
		report.snapshot(slide, 4, 0);
		screen.redraw(screen, screen.offset);
		screen.group.setPosition(600, 300);

		trace("GridScene checking out");
	}
}
