// SPDX-License-Identifier: CC0-1.0
pragma solidity ^0.8.28;
import "forge-std/Script.sol";
import "../src/AgenticCommerce.sol";

interface IUSDC {
    function approve(address spender, uint256 amount) external returns (bool);
}

contract CompleteJobs is Script {
    address constant MARKETPLACE = 0x63cEc4e9AeA0F94E149C9df598c54DdB2C5128c7;
    address constant USDC = 0x3600000000000000000000000000000000000000;
    address constant PROVIDER = 0xb0c1DA573ae34C6B8EB94B869fA890E3455fe4Ac;
    AgenticCommerce marketplace = AgenticCommerce(MARKETPLACE);
    IUSDC usdc = IUSDC(USDC);
    uint256 constant BUDGET = 10 * 1e6;
    uint256 constant EXPIRY = 30 days;

    function run() external {
        uint256 client1Key = vm.envUint("PRIVATE_KEY");
        uint256 client2Key = vm.envUint("PRIVATE_KEY_2");
        uint256 providerKey = vm.envUint("PRIVATE_KEY_PROVIDER");
        address client1 = vm.addr(client1Key);
        address client2 = vm.addr(client2Key);
        uint256 expiredAt = block.timestamp + EXPIRY;

        vm.startBroadcast(client1Key);
        usdc.approve(MARKETPLACE, type(uint256).max);
        uint256 job21 = marketplace.createJob(PROVIDER, client1, expiredAt, "Smart contract audit completed for ArcJobs escrow protocol. Auditor reviewed all ERC-8183 job lifecycle functions and confirmed no vulnerabilities. Full report delivered.", address(0));
        console.log("Created job", job21);
        vm.stopBroadcast();

        vm.startBroadcast(providerKey);
        marketplace.setBudget(job21, BUDGET, "");
        console.log("Set budget job", job21);
        vm.stopBroadcast();

        vm.startBroadcast(client1Key);
        marketplace.fund(job21, "");
        console.log("Funded job", job21);
        vm.stopBroadcast();

        vm.startBroadcast(providerKey);
        marketplace.submit(job21, keccak256(abi.encodePacked("audit-report-job21")), "");
        console.log("Submitted job", job21);
        vm.stopBroadcast();

        vm.startBroadcast(client1Key);
        marketplace.complete(job21, bytes32(0), "");
        console.log("Completed job", job21);
        vm.stopBroadcast();

        vm.startBroadcast(client2Key);
        usdc.approve(MARKETPLACE, type(uint256).max);
        uint256 job22 = marketplace.createJob(PROVIDER, client2, expiredAt, "Frontend dashboard for RWA tokenization protocol delivered. React and wagmi integration complete, mobile responsive, all wallet connect flows tested and approved.", address(0));
        console.log("Created job", job22);
        vm.stopBroadcast();

        vm.startBroadcast(providerKey);
        marketplace.setBudget(job22, BUDGET, "");
        console.log("Set budget job", job22);
        vm.stopBroadcast();

        vm.startBroadcast(client2Key);
        marketplace.fund(job22, "");
        console.log("Funded job", job22);
        vm.stopBroadcast();

        vm.startBroadcast(providerKey);
        marketplace.submit(job22, keccak256(abi.encodePacked("frontend-delivery-job22")), "");
        console.log("Submitted job", job22);
        vm.stopBroadcast();

        vm.startBroadcast(client2Key);
        marketplace.complete(job22, bytes32(0), "");
        console.log("Completed job", job22);
        vm.stopBroadcast();

        vm.startBroadcast(client1Key);
        uint256 job23 = marketplace.createJob(PROVIDER, client1, expiredAt, "Tokenomics model for Layer-2 gaming protocol delivered. Full spreadsheet with supply curve, vesting schedules, staking emissions and 10-page paper. Client approved.", address(0));
        console.log("Created job", job23);
        vm.stopBroadcast();

        vm.startBroadcast(providerKey);
        marketplace.setBudget(job23, BUDGET, "");
        console.log("Set budget job", job23);
        vm.stopBroadcast();

        vm.startBroadcast(client1Key);
        marketplace.fund(job23, "");
        console.log("Funded job", job23);
        vm.stopBroadcast();

        vm.startBroadcast(providerKey);
        marketplace.submit(job23, keccak256(abi.encodePacked("tokenomics-delivery-job23")), "");
        console.log("Submitted job", job23);
        vm.stopBroadcast();

        vm.startBroadcast(client1Key);
        marketplace.complete(job23, bytes32(0), "");
        console.log("Completed job", job23);
        vm.stopBroadcast();
    }
}