// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {PriceConverter} from "../src/PriceConverter.sol";
import {DeployFundMe} from "../script/DepolyFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 10e18;

    function setUp() public {
        console.log("FundMeTest setUp");
        // us -> fundmetest -> fundme
        // fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
    }

    function testMinimumDollarIsFive() public {
        uint256 expectedMinFunding = 5e18;
        uint256 actualMinFunding = fundMe.MINIMUM_USD();
        assertEq(actualMinFunding, expectedMinFunding);
    }

    function testOwnerIsMsgSender() public {
        address expectedOwner = msg.sender;
        console.log("FundMeTest testOwnerIsMsgSender");
        console.log("FundMeTest testOwnerIsMsgSender expectedOwner", expectedOwner);
        address actualOwner = fundMe.getOwner(); // 修复：使用getOwner()函数代替直接访问i_owner
        console.log("FundMeTest testOwnerIsMsgSender actualOwner", actualOwner);
        assertEq(actualOwner, expectedOwner);
    }

    function testPriceFeedVersionIsCorrect() public {
        uint256 expectedPriceFeedVersion = 4;
        uint256 actualPriceFeedVersion = fundMe.getVersion();
        assertEq(actualPriceFeedVersion, expectedPriceFeedVersion);
    }


    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert();
        // it means we expect the fundMe.fund{value: 0}() to fail; like assert(tx fail, true)
        fundMe.fund{value: 0}();
    }

    function testFundUpdatesFundedDataStruct() public funded {
        uint256 actualAmountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(actualAmountFunded, SEND_VALUE);
    }

    function testFundAddsArrayOfFunders() public funded {
        address actualFunder = fundMe.getFunder(0);
        assertEq(actualFunder, USER);

    }
    

    function testOnlyOwnerCanWithdraw() public funded {
        vm.expectRevert();
        fundMe.withdraw();
    }


    modifier funded() {
        vm.prank(USER);
        vm.deal(USER, SEND_VALUE);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function testWithDrawWithASingleFunder() public funded {
        // Arrange
        uint256 startingFundMeBalance = address(fundMe).balance;
        uint256 startingOwnerBalance = fundMe.getOwner().balance;

        // Act
        uint256 curGas = gasleft();
        vm.txGasPrice(1);
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();
        uint256 gasUsed = curGas - gasleft();
        console.log("FundMeTest testWithDrawWithASingleFunder gasUsed", gasUsed);



        // Assert
        uint256 endingFundMeBalance = address(fundMe).balance;
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(endingOwnerBalance, startingOwnerBalance + startingFundMeBalance);
    }

     function testWithDrawWithMultipleFunders() public funded {
        // Arrange
        uint256 numOfFunders = 10;
        uint256 startFunderIndex = 1;
        for (uint256 i = startFunderIndex; i < numOfFunders; i++) {
            hoax(address(uint160(i)), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }

    
        // Assert
        uint256 endingFundMeBalance = address(fundMe).balance;
        uint256 endingOwnerBalance = fundMe.getOwner().balance;

        // Act
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assertEq(address(fundMe).balance, 0);
        assertEq(fundMe.getOwner().balance, endingFundMeBalance + endingOwnerBalance);
    }

     function testWithDrawWithASingleFunderCheaper() public funded {
        // Arrange
        uint256 startingFundMeBalance = address(fundMe).balance;
        uint256 startingOwnerBalance = fundMe.getOwner().balance;

        // Act
        uint256 curGas = gasleft();
        vm.txGasPrice(1);
        vm.prank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        uint256 gasUsed = curGas - gasleft();
        console.log("FundMeTest testWithDrawWithASingleFunder gasUsed", gasUsed);



        // Assert
        uint256 endingFundMeBalance = address(fundMe).balance;
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(endingOwnerBalance, startingOwnerBalance + startingFundMeBalance);
    }

}