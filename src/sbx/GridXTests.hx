package sbx;
import Assertion.*;
import sbx.UpdateableScene;
import hxd.Res;

import sbx.GridX;

class GridXTests {
	public function new() {
		trace("## GridXTests");
		
		test_noob();
		test_area();
		test_grid();
		test_grid_offset();
		test_offset_grid_iterator();
		test_stack();
		test_neighbor_report();
		test_grid_projector_rule();
		
		test_grid_safe_get_cell();
		test_grid_projector();
	}
	function test_noob() {
		trace("# test_noob");
		var x : TileX = 0;
		var y : TileY = 0;
		var t : TileCoords = {x: y, y: x};
		x = y;
	}
	function test_area() {
		var a = new Area(4, 4);
		var b = new Area(4, 4);
		b.set_position(2, 2);
		var c = a.overlap(b);

		assert(c.right == 4);
		assert(c.bottom == 4);
		assert(c.top == 2);
		assert(c.left == 2);

		a = new Area(4, 4);
		b = new Area(4, 4);
		b.set_position(-2, -2);
		var c = a.overlap(b);

		assert(c.right == 2);
		assert(c.bottom == 2);
		assert(c.top == 0);
		assert(c.left == 0);

		a = new Area(4, 4);
		b = new Area(4, 4);
		b.set_position(2, 0);
		var c = a.overlap(b);

		assert(c.right == 4);
		assert(c.bottom == 4);
		assert(c.top == 0);
		assert(c.left == 2);

	}
	function test_grid_safe_get_cell() {
		trace("# test_grid_safe_get_cell");

	}
	function test_grid() {
		trace("# test_grid");
		var g = new Grid({width: 10, height: 10}, {width: 57, height: 31});
		var counter = 0;
		for (idx => pos in new GridIterator(g.cell_size.width, g.cell_size.height)) {
			g.cells[idx] = counter;
			counter++;
		}
		assert(g.cells[99] == 99);

		assert(g.top() == 0);
		assert(g.left() == 0);
		assert(g.bottom() == 10);
		assert(g.right() == 10);

		var g2 = new Grid({width: 3, height: 3}, {width: 57, height: 31});
		g2.set_offset(1, 1);
		assert(g2.top() == 1);
		assert(g2.left() == 1);
		assert(g2.bottom() == 4);
		assert(g2.right() == 4);

		g2.set_cell(3, 3, 15);

		assert(g2.cells[4] == (57 * 31));
	}
	function test_grid_offset() {
		trace("# test_grid_offset");
		var g = new Grid({width: 4, height: 3}, {width: 57, height: 31}).set_offset(12, 12);
		assert(g.cell_index(13, 13) == 5);
		assert(g.raw_cell_index(1, 1) == 5);
		assert(g.raw_cell_index(0, 0) == 0);
		assert(g.raw_cell_index(0, 1) == 4);
		assert(g.raw_cell_index(2, 1) == 6);
	}
	function test_offset_grid_iterator() {
		trace("# test_offset_grid_iterator");
		// grid a, grid b
		// they overlap -> get iterator for the entire overlap
		
		//grid a -> 3x3, (1, 1) offset (this is NOT at 0,0)
		// 0 1 2
	 	// 3 4 5
		// 6 7 8
		
		// grid b-> (1x1) 2,2 offset
		// X

		// combined, on the literal grid plane (. is 'blank' standin)
		//   x0 1 2 3
		// y+--------
		// 0| . . . .
		// 1| . 0 1 2
		// 2| . 3 X 5
		// 3| . 6 7 8

		// a : 1..3
		// b : 2..2


		var a = new Grid({width: 3, height: 3}, {width: 57, height: 31}).set_offset(1, 1);
		var b = new Grid({width: 1, height: 1}, {width: 57, height: 31}).set_offset(2, 2);
		b.cells[0] = 42;

		// this will produce an iterator that is at cell 4 of grid a and cell 0 of grid B
		for (idx => pos in new GridOverlapIterator(a, b)) {
			assert(pos.x == 2);
			assert(pos.y == 2);
			assert(a.cell_index(2, 2) == 4);
			assert(b.cell_index(2, 2) == 0);
			assert(idx == 0);
			return;
		}
	}
	function test_stack() {
		var s = new Stack(new ThreeDimensions(10, 10, 3));
		
		var counter = 0;
		for(layer_index in 0...3) {
			for (idx => pos in new GridIterator(10, 10)) {
				s.layers[layer_index].cells[idx] = counter;
				counter++;
			}
		}
		assert(s.layers[2].cells[99] == 299);


	}
	function test_neighbor_report() {
		trace("# test_neighbor_report");
		var source:Grid = new Grid({width: 3, height: 3}, {width: 3, height: 3});
		for (i in 0...9) {
			source.cells[i] = i;
		}
		var report = new NeighborReport(source.blank);
		assert(report.cells[7] == 9);
		var clean_report = new NeighborReport(source.blank);

		// source    report for 0
		// 0 1 2     9 9 9
		// 3 4 5     9 . 1
		// 6 7 8     9 3 4
		clean_report.snapshot(source, 0, 0);
		report.snapshot(source, 0, 0);
		assert(clean_report.matches(report));
		source.cells[1] = 4;
		report.snapshot(source, 0, 0);
		assert(!clean_report.matches(report));
		assert(report.cells[4] == 4);
		source.cells[1] = 9;
	}
	function test_grid_projector() {
		trace("# test_grid_projector");
		var roguelike_tiles = Res.roguelikeSheet_transparent.toTile();

		var source:Grid = new Grid({width: 3, height: 3}, {width: 57, height: 31});
		source.set_texture(roguelike_tiles, new UpdateableScene());

		// 0 1 2
		// 3 4 5
		// 6 7 8
		for(i in 0...9) {
			source.cells[i] = i;
		}
		// 9 9 9 
		// 9 4 9
		// 9 9 9
		var slide:Grid = new Grid({width: 3, height: 3}, {width: 57, height: 31});
		slide.set_texture_from_grid(source);
		var marker = slide.pen(3, 1);
		slide.set_cell(1, 1, marker);

		var projector = new GridProjector(source);
		projector.add_3x3_grid(3, 1);

		var screen:Grid = new Grid({width: 3, height: 3}, {width: 57, height: 31});
		projector.project(slide, screen);
// TODO: write the rule matcher -> rules exist just not being applied
// if rule matches, set destination cell to the source rule's target
		assert(screen.cells[0] == 2);
		assert(screen.cells[1] == 3);
		assert(screen.cells[2] == 4);
		assert(screen.cells[3] == 59);
		assert(screen.cells[4] == 60);
		assert(screen.cells[5] == 61);
		assert(screen.cells[6] == 116);
		assert(screen.cells[7] == 117);
		assert(screen.cells[8] == 118);
	}
	function test_grid_projector_rule() {
		trace("# test_grid_projector_rule");
		var slide = new Grid({width: 3, height: 3}, {width: 57, height: 31});
		slide.cells[4] = slide.pen(3, 1);
		var projector = new GridProjector(slide);
		var rule = projector.add_rule(slide.pen(2, 0)).report.set_se(slide.pen(3, 1));
		assert(rule.cells[7] == 60);
		var active = new NeighborReport(slide.blank);
		active.snapshot(slide, 0, 0);
		assert(rule.matches(active));
	}
}