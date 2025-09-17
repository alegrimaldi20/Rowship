// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/ALM.sol";

contract Deploy is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        vm.startBroadcast(deployerPrivateKey);

        // Dirección del pool ShadowDEX en la red que uses
        address pool = 0x2C13383855377faf5A562F1AeF47E4be7A0f12Ac; // Ejemplo

        // Deploy ALM con el deployer como owner inicial
        ALM alm = new ALM(pool, deployer);

        vm.stopBroadcast();
        
        console.log("ALM deployed to:", address(alm));
        console.log("Owner:", alm.owner());
        console.log("Pool:", address(alm.pool()));
    }
}
