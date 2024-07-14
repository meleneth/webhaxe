package sbx;
import Assertion.*;
import sbx.UpdateableScene;

typedef TileX = Int;
typedef TileY = Int;
typedef TileId = Int;
typedef TileIndex = Int;

typedef TileCoords = {
	x : TileX,
	y : TileY
}
typedef Position = {
	x : Int,
	y : Int
};

typedef TwoDimensions = {
	public var width: Int;
	public var height: Int;
};

typedef TileDimensions = {
	public var width : TileX;
	public var height : TileY;
}

class ThreeDimensions {
	public var width:Int;
	public var height:Int;
	public var depth:Int;
	public inline function new(width:Int, height:Int, depth:Int) {
		this.width = width;
		this.height = height;
		this.depth = depth;
	}
}

class Stack {
	public var size : ThreeDimensions;
	public var layers : Array<Grid>;
	public var offset : Position;
	public inline function new(size : ThreeDimensions) {
		this.size = size;
		layers = new Array<Grid>();
		for(layer_index in 0...size.depth) {
			layers.push(new Grid({width: size.width, height: size.height}, {width: 57, height: 31}));	
		}
	}
}

class Area {
	// Origin is upper-left, as VGA intended
	public var top : Int = 0;
	public var bottom : Int;
	public var left : Int = 0;
	public var right : Int;
	public inline function new(width : Int, height : Int) {
		this.right = width;
		this.bottom = height;
	}
	public function set_position(x : Int, y: Int) {
		var width = this.width();
		this.left = x;
		this.right = x + width;
		var height = this.height();
		this.top = y;
		this.bottom = y + height;
	}
	public function move_relative(position : Position) {
		this.left = this.left + position.x;
		this.right = this.right + position.x;
		this.top = this.top + position.y;
		this.bottom = this.bottom + position.y;
	}
	public function width() {
		return this.right - this.left;
	}
	public function height() {
		return this.bottom - this.top;
	}
	public function overlap(area : Area) {
		// returns an area that represents the overlap (if any) of this area
		// and the given area.  If there is no overlap returns null?
		var a : Area = this;
		var b : Area = area;

		if (b.left < a.left) {
			a = area;
			b = this;
		}

		if (!(Math.max(a.left, b.left) < Math.min(a.right, b.right))) {
			return null;
		}

		var left : Int = b.left;
		var right : Int = Std.int(Math.min(b.right, a.right));

		a = this;
		b = area;

		if (b.top < a.top) {
			a = area;
			b = this;
		}

		if (!(Math.max(a.top, b.top) < Math.min(a.bottom, b.bottom))) {
			return null;
		}
		var bottom : Int = Std.int(Math.min(a.bottom, b.bottom));
		var height : Int = bottom - b.top;
		area = new Area(right - left, height);
		area.set_position(b.left, b.top);
	    return area;
	}
}

class GridIterator {
  var gridWidth : Int = 0;
  var gridHeight : Int = 0;
  var i : Int = -1;

  public inline function new(gridWidth:Int, gridHeight:Int) {
    this.gridWidth = gridWidth;
    this.gridHeight = gridHeight;
  }

  public inline function hasNext() {
    return i < (gridWidth * gridHeight) - 1;
  }

  public inline function next() {
    i++;
    return { key: i, value: { x: i % gridWidth, y: Std.int(i / gridWidth) } }
  }

  public function reset() {
	i = 0;
  }
}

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
