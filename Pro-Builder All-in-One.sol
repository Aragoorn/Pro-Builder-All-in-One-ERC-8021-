// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

contract UltimateBuilderProtocol {
    // آدرس شما به صورت ثابت و غیرقابل تغییر
    address payable public constant builder = payable(0xA1C6808b8f08D091e2826C9640Be302a310655E1); 
    
    uint256 public totalVaultValue;
    
    mapping(address => uint256) public userStakes;
    mapping(address => bool) public hasMinted;
    mapping(address => uint256) public userVotes;
    // اضافه شده برای محدودیت رای‌گیری
    mapping(address => bool) public hasVoted;

    event AttributedActivity(address indexed user, string action, bytes32 indexed builderTag);

    function _getBuilderTag() internal view returns (bytes32) {
        return keccak256(abi.encodePacked(builder, address(this)));
    }

    function deposit() external payable {
        require(msg.value > 0, "Amount > 0");
        userStakes[msg.sender] += msg.value;
        totalVaultValue += msg.value;
        emit AttributedActivity(msg.sender, "DEPOSIT", _getBuilderTag());
    }

    function unstake(uint256 amount) external {
        require(userStakes[msg.sender] >= amount, "No balance");
        userStakes[msg.sender] -= amount;
        totalVaultValue -= amount;
        
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
        
        emit AttributedActivity(msg.sender, "UNSTAKE", _getBuilderTag());
    }

    function mintNFT() external {
        require(!hasMinted[msg.sender], "Already minted");
        hasMinted[msg.sender] = true;
        emit AttributedActivity(msg.sender, "MINT", _getBuilderTag());
    }

    function castVote(uint256 proposalId) external {
        require(userStakes[msg.sender] > 0, "Stake first");
        require(!hasVoted[msg.sender], "Already voted"); // محدودیت رای‌گیری
        
        hasVoted[msg.sender] = true;
        userVotes[msg.sender] = proposalId;
        
        emit AttributedActivity(msg.sender, "VOTE", _getBuilderTag());
    }

    function withdrawAll() external {
        require(msg.sender == builder, "Only authorized builder");
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds");
        
        (bool success, ) = builder.call{value: balance}("");
        require(success, "Withdraw failed");
        
        emit AttributedActivity(msg.sender, "WITHDRAW", _getBuilderTag());
    }
}