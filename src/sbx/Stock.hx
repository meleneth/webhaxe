package sbx;

import h2d.Anim;
import h2d.Bitmap;
import h2d.Sprite;
import h2d.Text;
import h2d.Tile;
import hxd.Res;
import hxd.res.Font;

class Stock {
  public var name : String;
  public var price : Int;

  public function new(name : String) {
    this.name = name;
    price = 100;
  }
}

typedef HeldStock = {
	var stock:Stock;
	var shares:Int;
	var cost:Int;
}

class StockHolder {
  public var name : String;
  var cash : Int;
  public var stocks : List<HeldStock>;

  public function new (name : String, cash : Int) {
    this.name = name;
    this.cash = cash;
    stocks = new List<HeldStock>();
  }

  public function getCash() {
    return cash;
  }

  function increaseHoldings(stock : Stock, quantity : Int, price : Int) {
		for (heldstock in stocks) {
			if (heldstock.stock == stock) {
				heldstock.shares += quantity;
				heldstock.cost += price;
        return;
			}
		}
    stocks.add({stock: stock, shares: quantity, cost: price});
  }

  public function purchaseStock(stock : Stock, quantity : Int) {
    trace("Trying to buy stock");
    if(stock.price < 0) return;
    var total_price = quantity * stock.price;
    if (total_price > cash) return;
    this.increaseHoldings(stock, quantity, total_price);
    cash -= total_price;
    trace("Thought I bought stock");
  }
}

class StockExchange {
  public var name : String;
  public var stocks : List<Stock>;

  public function new(name) {
    this.stocks = new List<Stock>();
    this.name = name;
    this.add_new_stock("SBXC");
		this.add_new_stock("AAPL"); 
		this.add_new_stock("MSOFT"); 
		this.add_new_stock("GNU"); 
		this.add_new_stock("HOTA"); 
		this.add_new_stock("WREX");
		this.add_new_stock("ABCDE");
		this.add_new_stock("VIKING");
		var nustock = this.add_new_stock("BOAT");
 
  }

  function add_new_stock(name : String) : Stock {
    var stock = new Stock(name);
    this.stocks.add(stock);
    return stock;
  }

  public function update(dt : Float) {
    for(stock in stocks) {
			var movement = (1 - Math.round((Math.random() * 2)));
      stock.price += movement;
    }
  }
}