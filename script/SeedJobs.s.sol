// SPDX-License-Identifier: CC0-1.0
pragma solidity ^0.8.28;

import "forge-std/Script.sol";
import "../src/AgenticCommerce.sol";


contract SeedJobs is Script {
    address constant MARKETPLACE = 0x63cEc4e9AeA0F94E149C9df598c54DdB2C5128c7;
    address constant USDC = 0x3600000000000000000000000000000000000000;
    address constant PROVIDER = 0xb0c1DA573ae34C6B8EB94B869fA890E3455fe4Ac;
    AgenticCommerce marketplace = AgenticCommerce(MARKETPLACE);
    IERC20 usdc = IERC20(USDC);
    struct JobData { string description; uint256 budget; uint256 daysUntilExpiry; }

    function postJobs(uint256 privKey, JobData[] memory jobs) internal {
        address client = vm.addr(privKey);
        vm.startBroadcast(privKey);
        usdc.approve(MARKETPLACE, type(uint256).max);
        for (uint256 i = 0; i < jobs.length; i++) {
            uint256 expiredAt = block.timestamp + (jobs[i].daysUntilExpiry * 86400);
            uint256 jobId = marketplace.createJob(PROVIDER, client, expiredAt, jobs[i].description, address(0));
            
            console.log("Posted job", jobId);
        }
        vm.stopBroadcast();
    }

    function run() external {
        JobData[] memory w1 = new JobData[](7);
        w1[0] = JobData("Solidity dev for Base DeFi lending protocol. Deploy core lending pool with custom yield logic. Need 3+ audited contracts, gas-optimized, full test suite. Launching in 3 weeks.", 4200, 18);
        w1[1] = JobData("Smart contract audit for 3 EVM contracts covering staking and rewards. Need 5+ public audits, full report plus fixes in one round before testnet launch.", 2500, 9);
        w1[2] = JobData("Cross-chain bridge needs technical writer for dev docs and API references. Must explain Solidity mechanics clearly. Previous Web3 docs portfolio required.", 2100, 11);
        w1[3] = JobData("NFT launchpad on Base needs growth marketer for KOL outreach and airdrop strategy to drive 10k users in first month. Web3 network and proven numbers required.", 2600, 25);
        w1[4] = JobData("DeFi protocol needs data scientist for onchain analytics using Dune and custom queries. Build dashboards and turn raw metrics into alpha. Remote, paid in USDC.", 3100, 15);
        w1[5] = JobData("ZK identity protocol needs backend dev for Node.js and TypeScript APIs with wallet integrations. High concurrency, Postgres and WebSockets required.", 4500, 20);
        w1[6] = JobData("DeFi lending protocol on Arc needs Solidity dev for 3 core contracts. Lending pool plus rewards plus oracle integration. Prior audited contracts required.", 4200, 21);

        JobData[] memory w2 = new JobData[](7);
        w2[0] = JobData("DeFi DEX needs React and wagmi dev for full trading dashboard with wallet connect and charts. Figma ready. Ship premium degen UX fast.", 3800, 16);
        w2[1] = JobData("RWA protocol needs UI/UX designer for dApp dashboard and onboarding flow. Mobile-first, dark mode. Deliver Figma files and prototypes quickly.", 1800, 12);
        w2[2] = JobData("Layer-2 gaming chain needs tokenomics from scratch. Supply curve, vesting, staking, emissions. Deliver full spreadsheet plus 8-page breakdown.", 3200, 14);
        w2[3] = JobData("Solana protocol needs community manager for engagement and AMAs and to grow X and Telegram from 12k to 40k in 30 days. Proof of past growth required.", 2800, 30);
        w2[4] = JobData("Web3 education community needs video editor for weekly DeFi explainer reels. 60 to 90 seconds, crypto aesthetic, fast turnaround.", 950, 8);
        w2[5] = JobData("Decentralized network needs whitepaper explaining consensus and token utility. 12 to 15 pages, readable for developers and VCs. Previous crypto whitepapers required.", 2400, 13);
        w2[6] = JobData("RWA protocol needs React and wagmi dev for user dashboard with wallet connect, position view and claim UI. Contracts deployed, Figma provided.", 4500, 18);

        JobData[] memory w3 = new JobData[](6);
        w3[0] = JobData("DeFi casino project hiring Discord mod for raids, tickets, contests. Must be crypto native and enjoy running an active community server.", 1300, 14);
        w3[1] = JobData("DAO needs X and Telegram manager for daily posts, memes and threads that convert. Crypto-native voice only. Grow from 6k to 20k followers.", 1700, 21);
        w3[2] = JobData("DeFi protocol needs full brand system including logo, colors and social media banners for X, Telegram and Discord. Deliver editable Figma files.", 1200, 7);
        w3[3] = JobData("DeFi team needs audit for 2 Compound-style lending contracts with custom yield logic. Full report plus fixes in one round. Five or more public audits required.", 3200, 10);
        w3[4] = JobData("Layer-2 gaming protocol needs tokenomics for supply, vesting, liquidity incentives and staking. Deliver spreadsheet model plus 10-page tokenomics paper.", 3900, 14);
        w3[5] = JobData("Solana protocol needs community manager for daily engagement and AMAs. Must be deep in crypto Twitter with proven growth from previous projects.", 2000, 30);

        postJobs(vm.envUint("PRIVATE_KEY"), w1);
        postJobs(vm.envUint("PRIVATE_KEY_2"), w2);
        postJobs(vm.envUint("PRIVATE_KEY_3"), w3);
    }
}