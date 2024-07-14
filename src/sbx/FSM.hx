package sbx;

class FSMState {
	var name : String;

	public var _onEnterHandler : Void->Void;
	public var _onExitHandler : Void->Void;

	var _possible_transitions : Array<FSMState>;

	public function new(name : String) {
		this.name = name;
		this.setOnEnterHandler(() -> return);
		this.setOnExitHandler(() -> return);
		this._possible_transitions = new Array<FSMState>();
	}

	public function setOnEnterHandler(callback : Void->Void) {
		this._onEnterHandler = callback;
	}

	public function setOnExitHandler(callback : Void->Void) {
		this._onExitHandler = callback;
	}

	public function allowTransition(state : FSMState) {
		this._possible_transitions.push(state);
	}

	public function is_transition_allowed(state : FSMState) {
		for (allowed_state in this._possible_transitions) {
			if (allowed_state == state)
				return true;
		}
		return false;
	}
}

class FSM {
	var name : String;
	var states : Array<FSMState>;
	var current_state : FSMState;
	var _initial_state : FSMState;

	public function new(name : String) {
		this.name = name;
		this.states = new Array<FSMState>();
	}

	public function addState(name : String) : FSMState {
		this.name = name;
		var state = new FSMState(name);
		states.push(state);
		return state;
	}

	public function setInitialState(state : FSMState) {
		this._initial_state = state;
		this.current_state = state;
	}

	public function transition(newstate : FSMState) {
		if (this.current_state.is_transition_allowed(newstate)) {
			this.current_state._onExitHandler();
			this.current_state = newstate;
			this.current_state._onEnterHandler();
		}
	}
}