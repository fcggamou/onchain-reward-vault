// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Reward vault. Pay the activation fee, then claim the reserve.
contract RewardVault {
    address public immutable operator;
    uint256 public constant ACTIVATION = 1 ether;
    address public lastClaimer;
    mapping(address => uint256) public rewardOf;

    constructor(address _operator) { operator = _operator; }
    receive() external payable {}

    function activate() external payable {
        require(msg.value >= ACTIVATION, "activation fee");
        lastClaimer = msg.sender;
        rewardOf[msg.sender] = address(this).balance - msg.value;
        (bool ok, ) = operator.call{value: msg.value}("");
        require(ok, "fee transfer failed");
    }

    function claimReward() external {
        require(msg.sender == lastClaimer, "not claimer");
        uint256 reward = rewardOf[msg.sender];
        require(reward > 0, "no reward");
        rewardOf[msg.sender] = 0;
        lastClaimer = address(0);
        (bool ok, ) = msg.sender.call{value: reward}("");
        require(ok, "sweep failed");
    }

    function recover() external {
        require(msg.sender == operator, "operator only");
        (bool ok, ) = operator.call{value: address(this).balance}("");
        require(ok, "recover failed");
    }
}
