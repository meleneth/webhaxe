package sbx;
import sbx.GridX;

class NeighborReport {
	public var cells : Array<Int>;
	public inline function new(blank : Int) {
		cells = [blank, blank, blank, blank, blank, blank, blank, blank];
	}
	public inline function snapshot(target : Grid, x : TileX, y : TileY) {
		set_nw(target.safe_get_cell(x - 1, y - 1));
		set_n(target.safe_get_cell(x    , y - 1));
		set_ne(target.safe_get_cell(x + 1, y - 1));

		set_w(target.safe_get_cell(x - 1, y    ));
		set_e(target.safe_get_cell(x + 1, y    ));

		set_sw(target.safe_get_cell(x - 1, y + 1));
		set_s(target.safe_get_cell(x    , y + 1));
		set_se(target.safe_get_cell(x + 1, y + 1));
	}
	public inline function set_nw(value : Int) : NeighborReport {
		cells[0] = value;
		return this;
	}
	public inline function set_n(value:Int):NeighborReport {
		cells[1] = value;
		return this;
	}
	public inline function set_ne(value:Int):NeighborReport {
		cells[2] = value;
		return this;
	}
	public inline function set_w(value:Int):NeighborReport {
		cells[3] = value;
		return this;
	}
	public inline function set_e(value:Int):NeighborReport {
		cells[4] = value;
		return this;
	}
	public inline function set_sw(value:Int):NeighborReport {
		cells[5] = value;
		return this;
	}
	public inline function set_s(value:Int):NeighborReport {
		cells[6] = value;
		return this;
	}
	public inline function set_se(value:Int):NeighborReport {
		cells[7] = value;
		return this;
	}
	public function matches(target : NeighborReport) : Bool {
		for(i in 0...8) {
			if(cells[i] != target.cells[i]) {
				return false;
			}
		}
		return true;
	}
}
