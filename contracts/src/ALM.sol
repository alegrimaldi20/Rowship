// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

import { IShadowDEX } from "./interfaces/ISwadowDEX.sol";

contract ALM is Ownable {
    using SafeERC20 for IERC20;

    IShadowDEX public immutable pool;

    address public immutable token0;
    address public immutable token1;
    uint24 public immutable fee;

    int24 public lastLower;
    int24 public lastUpper;

    address public keeper;
    uint256 public minTimeBetweenRebalances = 30;
    uint256 public lastRebalanceTs;

    // Nuevo: tracking de depósitos por usuario
    mapping(address => uint256) public depositsToken0;
    mapping(address => uint256) public depositsToken1;

    event KeeperChanged(address indexed newKeeper);
    event Deposited(address indexed user, uint256 amt0, uint256 amt1);
    event Rebalanced(int24 lower, int24 upper, uint256 amt0, uint256 amt1);
    event FeesCollectedToOwner(uint256 amt0, uint256 amt1);
    event EmergencyWithdraw(address to, uint256 amt0, uint256 amt1);

    modifier onlyKeeperOrOwner() {
        require(msg.sender == owner() || msg.sender == keeper, "ALM: not keeper/owner");
        _;
    }

    constructor(address _pool, address initialOwner) Ownable(initialOwner) {
        require(_pool != address(0), "ALM: zero pool addr");
        pool = IShadowDEX(_pool);
        token0 = pool.token0();
        token1 = pool.token1();
        fee = pool.fee();
    }

    // --- Admin ---
    function setKeeper(address _k) external onlyOwner {
        keeper = _k;
        emit KeeperChanged(_k);
    }

    function setMinTimeBetweenRebalances(uint256 _s) external onlyOwner {
        minTimeBetweenRebalances = _s;
    }

    // --- Deposit abierto ---
    function deposit(uint256 amt0, uint256 amt1) external {
        if (amt0 > 0) {
            IERC20(token0).safeTransferFrom(msg.sender, address(this), amt0);
            depositsToken0[msg.sender] += amt0;
        }
        if (amt1 > 0) {
            IERC20(token1).safeTransferFrom(msg.sender, address(this), amt1);
            depositsToken1[msg.sender] += amt1;
        }
        emit Deposited(msg.sender, amt0, amt1);
    }

    // --- Internals ---
    function _alignedTick(int24 tick, int24 spacing) internal pure returns (int24) {
        if (spacing == 0) return tick;
        if (tick >= 0) return (tick / spacing) * spacing;
        int24 div = (tick - (spacing - 1)) / spacing;
        return div * spacing;
    }

    // --- Core: Rebalance ---
    function rebalance(uint128 liquidityAmt) external onlyKeeperOrOwner {
        require(block.timestamp >= lastRebalanceTs + minTimeBetweenRebalances, "ALM: rate limited");

        (, int24 tick,,,,,) = pool.slot0();
        int24 spacing = pool.tickSpacing();
        int24 aligned = _alignedTick(tick, spacing);
        int24 lower = aligned;
        int24 upper = aligned + spacing;

        uint256 bal0 = IERC20(token0).balanceOf(address(this));
        uint256 bal1 = IERC20(token1).balanceOf(address(this));
        require(bal0 > 0 || bal1 > 0, "ALM: no funds");

        // Aprobar balances actuales al pool
        IERC20(token0).approve(address(pool), 0);
        IERC20(token0).approve(address(pool), bal0);

        IERC20(token1).approve(address(pool), 0);
        IERC20(token1).approve(address(pool), bal1);

        (uint256 used0, uint256 used1) = pool.mint(
            address(this),
            lower,
            upper,
            liquidityAmt,
            abi.encode(msg.sender)
        );

        lastLower = lower;
        lastUpper = upper;
        lastRebalanceTs = block.timestamp;

        emit Rebalanced(lower, upper, used0, used1);
    }

    // --- Fees ---
    function collectFeesToOwner() external onlyKeeperOrOwner {
        (uint128 amount0, uint128 amount1) = pool.collect(
            owner(),
            lastLower,
            lastUpper,
            type(uint128).max,
            type(uint128).max
        );
        emit FeesCollectedToOwner(amount0, amount1);
    }

    // --- Emergencia ---
    function emergencyWithdraw(address to) external onlyOwner {
        uint256 a0 = IERC20(token0).balanceOf(address(this));
        uint256 a1 = IERC20(token1).balanceOf(address(this));
        if (a0 > 0) IERC20(token0).safeTransfer(to, a0);
        if (a1 > 0) IERC20(token1).safeTransfer(to, a1);
        emit EmergencyWithdraw(to, a0, a1);
    }

    // --- View helpers ---
    function info() external view returns (address _token0, address _token1, uint24 _fee, int24 lower, int24 upper) {
        return (token0, token1, fee, lastLower, lastUpper);
    }

    function poolTick() external view returns (int24 tick) {
        (, tick,,,,,) = pool.slot0();
    }

    function balances() public view returns (uint256 b0, uint256 b1) {
        b0 = IERC20(token0).balanceOf(address(this));
        b1 = IERC20(token1).balanceOf(address(this));
    }
}





