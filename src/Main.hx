import hxsl.Types.ChannelTextureType;
import h2d.Anim;
import h2d.Bitmap;
import h2d.Sprite;
import h2d.Text;
import h2d.Tile;
import hxd.Res;
import hxd.res.Font;
import tweenx909.TweenX;
import tweenx909.advanced.UpdateModeX;

import sbx.FSM;
import sbx.Stock;
import scene.ExchangeScene;
import scene.WolfScene;
import scene.TileScene;
import scene.GridScene;
import sbx.UpdateableScene;
import h2d.Anim;
import h2d.Bitmap;
import h2d.Sprite;
import h2d.Text;
import h2d.Tile;
import hxd.Res;
import hxd.res.Font;


class Main extends hxd.App {
	public var nextState:FSMState;

	var fsm:FSM;
	var scene_runtime:Float;
	var exchange : StockExchange;

	override function init() {
        var tf = new h2d.Text(hxd.res.DefaultFont.get(), s2d);
        tf.text = "Hello World !";
		Res.initEmbed();
		TweenX.updateMode = UpdateModeX.MANUAL;
		trace("-- Engine Startup --");

		exchange = new StockExchange("WikiExchange");

    	scene_runtime = 0.0;
		fsm = new FSM("Flipper");
		var flipstate = fsm.addState("flip");
		var flopstate = fsm.addState("flop");
		var flapstate = fsm.addState("flap");
		var fnarstate = fsm.addState("fnar");

		nextState = flopstate;

		flipstate.allowTransition(flopstate);
		flopstate.allowTransition(flapstate);
		flapstate.allowTransition(fnarstate);
		fnarstate.allowTransition(flipstate);


		fsm.setInitialState(flipstate);

		var tf = new h2d.Text(hxd.res.DefaultFont.get(), s2d);
		tf.text = "Hello World !";
		tf.textColor = 0xff00ffff;
		flipstate.setOnEnterHandler(function() {
            trace("flipstate");
      		var scene = new WolfScene();
			this.setUpdateableScene(scene);
      		scene.init();
			nextState = flopstate;
		});
		flopstate.setOnEnterHandler(function() {
            trace("flopstate");
			var scene = new ExchangeScene();
			scene.setExchange(exchange);
      		scene.init();
			this.setUpdateableScene(scene);
			nextState = flapstate;
		});
		flapstate.setOnEnterHandler(function() {
            trace("flapstate");
			var scene = new TileScene();
			scene.init();
			this.setUpdateableScene(scene);
			nextState = flipstate;
		});
		fnarstate.setOnEnterHandler(function() {
            trace("fnarstate");
			var scene = new GridScene();
			scene.init();
			this.setUpdateableScene(scene);
			nextState = flipstate;
		});


		var scene = new GridScene();
		scene.init();
		this.setUpdateableScene(scene);

	}
	
  var _updateableScene:UpdateableScene;
	function setUpdateableScene(scene:UpdateableScene) {
		_updateableScene = scene;
		this.setScene(scene);
	}

	override function update(dt:Float) {
		TweenX.manualUpdate(dt);

    	scene_runtime += dt;
    	if(scene_runtime > 5.0) {
    	  	scene_runtime = 0.0;
      		fsm.transition(nextState);
    	}
		_updateableScene.update(dt);
	}

	static function main() {
		new Main();
	}
}




