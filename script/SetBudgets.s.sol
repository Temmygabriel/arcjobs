// SPDX-License-Identifier: CC0-1.0
pragma solidity ^0.8.28;
import "forge-std/Script.sol";
import "../src/AgenticCommerce.sol";
contract SetBudgets is Script {
    address constant MARKETPLACE = 0x63cEc4e9AeA0F94E149C9df598c54DdB2C5128c7;
    AgenticCommerce marketplace = AgenticCommerce(MARKETPLACE);
    function run() external {
        uint256 providerKey = vm.envUint("PRIVATE_KEY_PROVIDER");
        vm.startBroadcast(providerKey);
        uint256[20] memory budgets = [uint256(4200),2500,2100,2600,3100,4500,4200,3800,1800,3200,2800,950,2400,4500,1300,1700,1200,3200,3900,2000];
        for (uint256 i = 1; i <= 20; i++) {
            marketplace.setBudget(i, budgets[i-1] * 1e6, "");
            console.log("Set budget for job", i);
        }
        vm.stopBroadcast();
    }
}
