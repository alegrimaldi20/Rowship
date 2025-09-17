// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Forge
import "forge-std/Test.sol";
import "forge-std/console.sol";

// Contrato bajo prueba
import "../src/ALM.sol";

// Interfaces necesarias
import "../src/interfaces/IUniswapV3Pool.sol";
import "../src/interfaces/INonfungiblePositionManager.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// Mock contracts para simular tokens ERC20
contract MockERC20 is IERC20 {
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    uint256 private _totalSupply;
    string public name;
    string public symbol;
    uint8 public decimals;

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
    }

    function totalSupply() external view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) external view override returns (uint256) {
        return _balances[account];
    }

    function transfer(address to, uint256 amount) external override returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function allowance(address owner, address spender) external view override returns (uint256) {
        return _allowances[owner][spender];
    }

    function approve(address spender, uint256 amount) external override returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external override returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "ERC20: insufficient allowance");
        _transfer(from, to, amount);
        _approve(from, msg.sender, currentAllowance - amount);
        return true;
    }

    function mint(address to, uint256 amount) external {
        _totalSupply += amount;
        _balances[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from zero address");
        require(to != address(0), "ERC20: transfer to zero address");
        uint256 fromBalance = _balances[from];
        require(fromBalance >= amount, "ERC20: insufficient balance");
        _balances[from] = fromBalance - amount;
        _balances[to] += amount;
        emit Transfer(from, to, amount);
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from zero address");
        require(spender != address(0), "ERC20: approve to zero address");
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }
}

// Mock ShadowDEX Pool
contract MockShadowDEXPool is IUniswapV3Pool {
    address private _token0;
    address private _token1;
    uint24 private _fee;
    int24 private _tickSpacing;
    int24 private _currentTick = 0;
    uint160 private _sqrtPriceX96 = 79228162514264337593543950336;

    constructor(address token0_, address token1_, uint24 fee_) {
        _token0 = token0_;
        _token1 = token1_;
        _fee = fee_;

        if (fee_ == 500) _tickSpacing = 10;
        else if (fee_ == 3000) _tickSpacing = 60;
        else if (fee_ == 10000) _tickSpacing = 200;
        else _tickSpacing = 1;
    }

    function slot0() external view returns (
        uint160 sqrtPriceX96_,
        int24 tick,
        uint16 observationIndex,
        uint16 observationCardinality,
        uint16 observationCardinalityNext,
        uint8 feeProtocol,
        bool unlocked
    ) {
        return (_sqrtPriceX96, _currentTick, 0, 0, 0, 0, true);
    }

    function setTick(int24 newTick) external {
        _currentTick = newTick;
    }

    function token0() external view returns (address) { return _token0; }
    function token1() external view returns (address) { return _token1; }
    function fee() external view returns (uint24) { return _fee; }
    function tickSpacing() external view returns (int24) { return _tickSpacing; }

    // Stub para compilar con ALM
    function mint(address, int24, int24, uint128, bytes calldata) external returns (uint256, uint256) {
        return (0, 0);
    }

    function collect(address, int24, int24, uint128, uint128) external returns (uint128, uint128) {
        return (0, 0);
    }
}

// Contrato de test principal
contract ALMTest is Test {
    ALM public alm;
    MockERC20 public token0;
    MockERC20 public token1;
    MockShadowDEXPool public pool;

    address public owner = address(this);
    address public keeper = address(0x123);
    address public user = address(0x456);

    uint24 constant FEE = 3000;
    uint256 constant INITIAL_BALANCE = 1000000e18;

    function setUp() public {
        token0 = new MockERC20("Token0", "T0", 18);
        token1 = new MockERC20("Token1", "T1", 18);

        if (address(token0) > address(token1)) {
            (token0, token1) = (token1, token0);
        }

        pool = new MockShadowDEXPool(address(token0), address(token1), FEE);
        alm = new ALM(address(pool), owner);

        token0.mint(owner, INITIAL_BALANCE);
        token1.mint(owner, INITIAL_BALANCE);
        token0.mint(user, INITIAL_BALANCE);
        token1.mint(user, INITIAL_BALANCE);

        token0.mint(address(alm), 100000e18);
        token1.mint(address(alm), 100000e18);

        alm.setKeeper(keeper);
    }

    function testInitialState() public {
        (address t0, address t1, uint24 fee, int24 lower, int24 upper) = alm.info();

        assertEq(t0, address(token0));
        assertEq(t1, address(token1));
        assertEq(fee, pool.fee());
        assertEq(lower, 0);
        assertEq(upper, 0);
        assertEq(alm.owner(), owner);
        assertEq(alm.keeper(), keeper);
    }
    
    function testDeposit() public {
        uint256 amount0 = 1000e18;
        uint256 amount1 = 2000e18;

        // Aprobar tokens
        token0.approve(address(alm), amount0);
        token1.approve(address(alm), amount1);

        // Preparar vm.expectEmit con el evento correcto
        vm.expectEmit(false, false, false, true);
        emit ALM.Deposited(address(this), amount0, amount1);

        // Llamar deposit
        alm.deposit(amount0, amount1);

        // Verificar balances
        assertEq(token0.balanceOf(address(alm)), 100000e18 + amount0);
        assertEq(token1.balanceOf(address(alm)), 100000e18 + amount1);
    }



    function testRebalanceFailsFromUnauthorized() public {
        _setupForRebalance();

        vm.prank(user);
        vm.expectRevert("ALM: not keeper/owner");
        alm.rebalance(100);
    }

    function testSetKeeper() public {
        address newKeeper = address(0x789);

        vm.expectEmit(true, true, true, true);
        emit ALM.KeeperChanged(newKeeper);

        alm.setKeeper(newKeeper);
        assertEq(alm.keeper(), newKeeper);
    }

    function testSetMinTimeBetweenRebalances() public {
        uint256 newTime = 60;
        alm.setMinTimeBetweenRebalances(newTime);
        assertEq(alm.minTimeBetweenRebalances(), newTime);
    }

    function testPoolTick() public {
        int24 tick = alm.poolTick();
        assertEq(tick, 0);

        pool.setTick(100);
        tick = alm.poolTick();
        assertEq(tick, 100);
    }

    function testTvlTokens() public {
        _setupForRebalance();

        (uint256 total0, uint256 total1) = alm.balances();
        uint256 bal0 = token0.balanceOf(address(alm));
        uint256 bal1 = token1.balanceOf(address(alm));

        assertEq(total0, bal0);
        assertEq(total1, bal1);
    }

    // Helper
    function _setupForRebalance() internal {
        uint256 amount0 = 1000e18;
        uint256 amount1 = 1000e18;

        token0.approve(address(alm), amount0);
        token1.approve(address(alm), amount1);
        alm.deposit(amount0, amount1);
    }
}