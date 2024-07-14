package scene;

import h2d.col.Voronoi.Halfedge;
import tweenx909.TweenX;
import hxd.res.DefaultFont;
import h2d.Anim;
import h2d.Bitmap;
import h2d.Sprite;
import h2d.Text;
import h2d.Tile;
import hxd.Res;
import hxd.res.Font;

import sbx.Stock;
import sbx.UpdateableScene;

typedef StockReadout = {
  var stock : Stock;
  var label : h2d.Text;
  var price : h2d.Text;
}

class StockBuyButton {
  var quantity : Int;
  var stock : Stock;
}


class BudgetValuePrinter {
  public var x : Int;
  public var y : Int;
  var xd : Int;
  var yd : Int;
  var scene : UpdateableScene;
  public function new ( scene : UpdateableScene, x : Int, y: Int) {
    this.scene = scene;
    this.x = x;
    this.y = y;
    xd = 0;
    yd = 20;
  }

  public function setHorizontal(xd : Int) {
    this.xd = xd;
    yd = 0;
  }

  public function print(message : String) : h2d.Text {
    var text = scene.createTextAt(x, y, message);
    this.advance();
    return text;
  }
	public function printInt(message : Int) : h2d.Text {
		var text = scene.createTextAt(x, y, '$message');
		this.advance();
    return text;
	}
  public function advance() {
		y += yd;
		x += xd;
  }
}

class OwnedStockDisplay {

}

typedef HeldStockDisplay = {
	var heldstock : HeldStock;
	var sharesLabel : h2d.Text;
	var costLabel : h2d.Text;
	var profitLabel : h2d.Text;
}

class ExchangeScene extends UpdateableScene {
  var exchange : StockExchange;
	var tf:h2d.Text;
  var bitmap : h2d.Bitmap;
	var cash_readout : h2d.Text;
  var labels : List<StockReadout>;
  var owned_display : List<HeldStockDisplay>;
  var player : StockHolder;
  var printer : BudgetValuePrinter;
	var networthLabel : h2d.Text;

  public function setExchange(exchange : StockExchange) {
    this.exchange = exchange;
    return this;
  }

  public function createStockPurchaseButton(x : Int, y : Int, quantity : Int, stock : Stock) {
    var stockText = this.createTextAt(x, y, 'buy ${quantity}');
		var interaction = new h2d.Interactive(stockText.textWidth, stockText.textHeight, stockText);
		var boundFunc = player.purchaseStock.bind(stock, quantity);
    interaction.onClick = function (e : hxd.Event) boundFunc();
    stockText.textColor = 0x00FF00FF;
  }

  override function init() {
    trace("gleet");
    owned_display = new List<HeldStockDisplay>();
    labels = new List<StockReadout>();
    tf = this.createTextAt(50, 50, "ExchangeScene");
    
    player = new StockHolder("player", 100000);

		var frame = Res.touch.toTile();
		bitmap = new Bitmap(frame, this);

		var interaction = new h2d.Interactive(frame.width, frame.height, bitmap);
    interaction.onClick = function(event : hxd.Event) bitmap.color.set(0, 1, 0);

    cash_readout = this.createTextAt(300, 400, '${player.getCash()}');
		networthLabel = this.createTextAt(300, 420, "");

    var y = 100;
    for(stock in exchange.stocks) {
      player.purchaseStock(stock, 1);
			var readout = this.createTextAt(425, 0, stock.name);
      var price = this.createTextAt(50, 0, '${stock.price}');
      labels.add({stock: stock, label: readout, price: price});
      this.createStockPurchaseButton(175, y, 1, stock);
			this.createStockPurchaseButton(250, y, 10, stock);
			this.createStockPurchaseButton(325, y, 100, stock);
			TweenX.to(readout, {y: y}).time(2);
			TweenX.to(price, {y: y}).time(2);
      y += 20;
    }
		printer = new BudgetValuePrinter(this, 50, 500);
		printer.print("Sell");
		printer.print("# shares");
		printer.print("Cost");
		printer.print("Profit");

		var carriage = new BudgetValuePrinter(this, 200, 500);
    carriage.setHorizontal(100);
    for(stock in player.stocks) {
      var printer = new BudgetValuePrinter(this, carriage.x, carriage.y);
      carriage.advance();
      var nameLabel = printer.print(stock.stock.name);
      var sharesLabel = printer.printInt(stock.shares);
      var costLabel = printer.printInt(stock.cost);
      var profitLabel = printer.printInt((stock.stock.price * stock.shares) - stock.cost);
      owned_display.add({heldstock: stock, sharesLabel: sharesLabel, profitLabel: profitLabel, costLabel: costLabel});
    }
  }

  override function update(dt : Float) {
    exchange.update(dt);
    for(label in labels) {
			label.price.text = '${label.stock.price}';
    }
    cash_readout.text = '${player.getCash()}';
    var net_worth = player.getCash();
    for(display in owned_display) {
      var heldstock = display.heldstock;
      display.profitLabel.text = '${(heldstock.stock.price * heldstock.shares ) - heldstock.cost}';
      display.costLabel.text = '${heldstock.cost}';
      display.sharesLabel.text = '${heldstock.shares}';
      net_worth += (heldstock.shares * heldstock.stock.price);
    }
    networthLabel.text = '${net_worth}';
  }
}
 