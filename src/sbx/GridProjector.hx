package sbx;
import sbx.GridX;
import sbx.Grid;

class GridProjectorRule {
	public var report : NeighborReport;
	public var blank : Int;
	public var target : Int = 0;
	public inline function new(blank : Int, target : Int) {
		this.blank = blank;
		this.target = target;
		this.report = new NeighborReport(blank);
	}
}
class GridProjector {
	var source : Grid;
	var rules : Array<GridProjectorRule>;
	public inline function new(source : Grid) {
		this.source = source;
		rules = [];
	}
	public inline function add_3x3_grid(x : TileX, y : TileY) {
		var center = source.pen(x, y);
		add_rule(source.pen(x - 1, y - 1)).report.set_se(center);
		add_rule(source.pen(x    , y - 1)).report.set_s(center);
		add_rule(source.pen(x + 1, y - 1)).report.set_sw(center);
		add_rule(source.pen(x - 1, y    )).report.set_e(center);
		add_rule(source.pen(x + 1, y    )).report.set_w(center);
		add_rule(source.pen(x - 1, y + 1)).report.set_ne(center);
		add_rule(source.pen(x    , y + 1)).report.set_n(center);
		add_rule(source.pen(x + 1, y + 1)).report.set_nw(center);

		add_rule(source.pen(x - 1, y    )).report.set_e(center).set_se(center);
		add_rule(source.pen(x + 1, y    )).report.set_w(center).set_sw(center);

		add_rule(source.pen(x    , y - 1)).report.set_s(center).set_se(center);
		add_rule(source.pen(x    , y + 1)).report.set_n(center).set_ne(center);

	}


	public inline function add_3x3_inner_2x2(x : TileX, y: TileY, inner_x:TileX, inner_y:TileY) {
		var center = source.pen(x, y);
		var report = add_rule(source.pen(inner_x, inner_y)).report;
		report.set_n(center);
		report.set_w(center);
		report.set_nw(center);

		report = add_rule(source.pen(inner_x + 1, inner_y)).report;
		report.set_n(center);
		report.set_e(center);
		report.set_ne(center);

		report = add_rule(source.pen(inner_x, inner_y + 1)).report;
		report.set_s(center);
		report.set_w(center);
		report.set_sw(center);

		report = add_rule(source.pen(inner_x + 1, inner_y + 1)).report;
		report.set_s(center);
		report.set_e(center);
		report.set_se(center);

		report = add_rule(source.pen(inner_x + 1, inner_y + 1)).report;
		report.set_s(center);
		report.set_e(center);
		report.set_se(center);
		report.set_sw(center);
		report.set_ne(center);

		report = add_rule(source.pen(inner_x + 1, inner_y)).report;
		report.set_nw(center);
		report.set_n(center);
		report.set_ne(center);
		report.set_e(center);
//		report.set_se(center);

		report = add_rule(source.pen(inner_x, inner_y + 1)).report;
		report.set_nw(center);
		report.set_w(center);
		report.set_sw(center);
		report.set_s(center);
	//	report.set_se(center);

	}
	public inline function project(slide : Grid, screen : Grid) {
		var	report = new NeighborReport(slide.blank);
		for (idx => pos in new GridOverlapIterator(slide, screen)) {
			var source_cell : TileIndex = slide.get_cell(pos.x, pos.y);
			if(source_cell != source.blank) {
				screen.set_cell(pos.x, pos.y, source_cell);
			} else {
				report.snapshot(slide, pos.x, pos.y);
				for(rule in rules) {
					if(rule.report.matches(report)) {
						screen.set_cell(pos.x, pos.y, rule.target);
					}
				}
			}
		}
	}
	public inline function add_rule(target : TileIndex) : GridProjectorRule {
		var rule : GridProjectorRule = new GridProjectorRule(source.blank, target);
		rules.push(rule);
		return rule;
	}
}
