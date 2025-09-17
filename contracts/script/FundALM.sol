// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/ALM.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract FundALM is Script {
    // Direcciones en Sonic mainnet
    address constant AML_CONTRACT = 0x74C9b79019B0C86157184091e56a39b8A5C17e53;  
    address constant USDC = 0x29219dd400f2Bf60E5a23d13Be72B486D4038894;
    address constant S_TOKEN = 0x039e2fB66102314Ce7b64Ce5Ce3E5183bc94aD38;
    address constant MY_WALLET = 0xB488ED620e4316f0Ec1704CBd5c83BfCC48250eF;  

    function run() external {
        vm.startBroadcast(MY_WALLET);

        ALM alm = ALM(AML_CONTRACT);
        IERC20 usdc = IERC20(USDC);
        IERC20 sToken = IERC20(S_TOKEN);

        // Transferir USDC y S Token desde tu wallet al ALM
        uint256 amountUSDC = 1e6;
        uint256 amountS = 3e18;    

        usdc.transfer(address(alm), amountUSDC);
        sToken.transfer(address(alm), amountS);

        console.log("USDC transferidos al ALM:", amountUSDC);
        console.log("S Token transferidos al ALM:", amountS);

        // Rebalancear liquidez
        uint128 liquidity = uint128(amountUSDC); // cantidad principal para rebalance
        alm.rebalance(liquidity);
        console.log("Rebalance ejecutado con liquidez:", liquidity);

        vm.stopBroadcast();
    }
}



