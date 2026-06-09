// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

interface IPair {
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1);
    function swap(uint256 amount0Out, uint256 amount1Out, address to) external;
}

contract LendingPool {
    IPair public pair;
    mapping(address => uint256) public deposits;
    
    constructor(address _pair) {
        pair = IPair(_pair);
    }
    
    // VULNERABLE: single-source oracle
    function getEthPrice() public view returns (uint256) {
        (uint112 reserve0, uint112 reserve1) = pair.getReserves();
        return (reserve1 * 1e18) / reserve0;
    }
    
    function deposit() external payable {
        deposits[msg.sender] += msg.value;
    }
    
    function borrow(uint256 ethAmount) external {
        uint256 ethPrice = getEthPrice();
        uint256 requiredCollateral = ethAmount * ethPrice * 2;
        require(deposits[msg.sender] >= requiredCollateral, "Not enough collateral");
    }
}
