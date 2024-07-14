package sbx;
import sbx.Grid;

class GridOverlapIterator {
	var a : Grid;
	var b : Grid;
	var gridWidth : Int = 0;
	var gridHeight : Int = 0;
	var gridXOffset : Int = 0;
	var gridYOffset :Int = 0;
	var i : Int = -1;

	public inline function offset_index(c : Int, d : Int, e : Int, f : Int){
		var sorted = [c, d, e, f];
		sorted.sort((s, t) -> s - t);
		return sorted[1];
	}
	public inline function new(a : Grid, b : Grid) {
		var dx:Int = Std.int(Math.min(a.right(), b.right()) - Math.max(a.left(), b.left()));
		var dy:Int = Std.int(Math.min(a.bottom(), b.bottom()) - Math.max(a.top(), b.top()));
		if (dx >= 0 && dy >= 0) {
			gridWidth = dx;
			gridHeight = dy;
			gridXOffset = offset_index(a.right(), b.right(), a.left(), b.left());
			gridYOffset = offset_index(a.top(), b.top(), a.bottom(), b.bottom());
		}
	}

	public inline function hasNext() {
		return i < (gridWidth * gridHeight) - 1;
	}

	public inline function next() {
		i++;
		var x = i % gridWidth;
		var y = Std.int(i / gridWidth);
		return {key: i,	value: {y: y + gridYOffset, x: x + gridXOffset}};
	}

	public function reset() {
		i = 0;
	}
}
