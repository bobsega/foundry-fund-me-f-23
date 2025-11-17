//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract InteractionsTest is Test {
    FundMe fundMe;
    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 1e17; // 0.1 ETH
    uint256 constant STARTING_BALANCE = 10 ether;

    function setUp() external {
        DeployFundMe deploy = new DeployFundMe();
        fundMe = deploy.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testUserCanFundInteractions() public {
        // Track initial balances
        uint256 initialUserBalance = USER.balance;
        uint256 initialContractBalance = address(fundMe).balance;
        
        console.log("Initial user balance:", initialUserBalance);
        console.log("Initial contract balance:", initialContractBalance);

        // User funds the contract
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        // Assertions for funding
        assertEq(fundMe.getAddressToAmountFunded(USER), SEND_VALUE);
        assertEq(address(fundMe).balance, initialContractBalance + SEND_VALUE);
        assertEq(USER.balance, initialUserBalance - SEND_VALUE);

        console.log("After funding - user balance:", USER.balance);
        console.log("After funding - contract balance:", address(fundMe).balance);

        // Test withdrawal (usually done by owner)
        uint256 ownerInitialBalance = fundMe.getOwner().balance;
        
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        // Assertions for withdrawal
        assertEq(address(fundMe).balance, 0);
        
        console.log("Final contract balance:", address(fundMe).balance);
    }
}