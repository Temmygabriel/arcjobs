// SPDX-License-Identifier: CC0-1.0
pragma solidity ^0.8.28;

import "forge-std/Test.sol";
import "../src/AgenticCommerce.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract MockUSDC is ERC20 {
    constructor() ERC20("USD Coin", "USDC") {}
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
    function decimals() public pure override returns (uint8) {
        return 6;
    }
}

contract AgenticCommerceTest is Test {
    AgenticCommerce public implementation;
    AgenticCommerce public marketplace;
    MockUSDC public usdc;

    address public admin = address(1);
    address public client = address(2);
    address public provider = address(3);
    address public evaluator = address(4);
    address public treasury = address(5);

    uint256 public constant JOB_BUDGET = 100e6; // 100 USDC
    uint256 public constant EXPIRY = 7 days;

    function setUp() public {
        usdc = new MockUSDC();
        vm.startPrank(admin);
        implementation = new AgenticCommerce();
        bytes memory initData = abi.encodeWithSelector(
            AgenticCommerce.initialize.selector,
            address(usdc),
            treasury
        );
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        marketplace = AgenticCommerce(address(proxy));
        vm.stopPrank();

        usdc.mint(client, 1000e6);
        vm.prank(client);
        usdc.approve(address(marketplace), type(uint256).max);
    }

    function testCreateJob() public {
        vm.prank(client);
        uint256 jobId = marketplace.createJob(
            provider,
            evaluator,
            block.timestamp + EXPIRY,
            "Build a landing page",
            address(0)
        );
        assertEq(jobId, 1);
        AgenticCommerce.Job memory job = marketplace.getJob(1);
        assertEq(job.client, client);
        assertEq(job.provider, provider);
        assertEq(job.evaluator, evaluator);
        assertEq(job.description, "Build a landing page");
        assertEq(uint(job.status), uint(AgenticCommerce.JobStatus.Open));
    }

    function testFullJobLifecycle() public {
        vm.prank(client);
        uint256 jobId = marketplace.createJob(
            provider,
            evaluator,
            block.timestamp + EXPIRY,
            "Design a logo",
            address(0)
        );

        vm.prank(provider);
        marketplace.setBudget(jobId, JOB_BUDGET, "");

        uint256 clientBalanceBefore = usdc.balanceOf(client);
        vm.prank(client);
        marketplace.fund(jobId, "");
        assertEq(usdc.balanceOf(client), clientBalanceBefore - JOB_BUDGET);
        assertEq(usdc.balanceOf(address(marketplace)), JOB_BUDGET);

        vm.prank(provider);
        marketplace.submit(jobId, keccak256("ipfs://my-deliverable"), "");

        uint256 providerBalanceBefore = usdc.balanceOf(provider);
        vm.prank(evaluator);
        marketplace.complete(jobId, bytes32(0), "");
        assertEq(usdc.balanceOf(provider), providerBalanceBefore + JOB_BUDGET);
        assertEq(usdc.balanceOf(address(marketplace)), 0);

        AgenticCommerce.Job memory job = marketplace.getJob(jobId);
        assertEq(uint(job.status), uint(AgenticCommerce.JobStatus.Completed));
    }

    function testClientCanRejectOpenJob() public {
        vm.prank(client);
        uint256 jobId = marketplace.createJob(
            provider,
            evaluator,
            block.timestamp + EXPIRY,
            "Write copy",
            address(0)
        );
        vm.prank(client);
        marketplace.reject(jobId, bytes32(0), "");
        AgenticCommerce.Job memory job = marketplace.getJob(jobId);
        assertEq(uint(job.status), uint(AgenticCommerce.JobStatus.Rejected));
    }

    function testClaimRefundAfterExpiry() public {
        vm.prank(client);
        uint256 jobId = marketplace.createJob(
            provider,
            evaluator,
            block.timestamp + EXPIRY,
            "Write a report",
            address(0)
        );
        vm.prank(provider);
        marketplace.setBudget(jobId, JOB_BUDGET, "");
        vm.prank(client);
        marketplace.fund(jobId, "");

        vm.warp(block.timestamp + EXPIRY + 1);
        uint256 clientBalanceBefore = usdc.balanceOf(client);
        marketplace.claimRefund(jobId);
        assertEq(usdc.balanceOf(client), clientBalanceBefore + JOB_BUDGET);

        AgenticCommerce.Job memory job = marketplace.getJob(jobId);
        assertEq(uint(job.status), uint(AgenticCommerce.JobStatus.Expired));
    }
}
