// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

contract CappedPerWalletToken is ERC20, Ownable, Pausable {
    uint256 public perWalletCap;
    mapping(address => uint256) public mintedBy;

    // This will run automatically and set deployer as owner
    constructor() ERC20("MyToken", "MTK") Ownable(msg.sender) {
        // 100,000 tokens with 18 decimals
        perWalletCap = 100000 * (10 ** decimals());
    }

    function mint(uint256 amount) external whenNotPaused {
        require(amount > 0, "Amount must be > 0");
        uint256 newMinted = mintedBy[msg.sender] + amount;
        require(newMinted <= perWalletCap, "Per-wallet mint cap exceeded");

        mintedBy[msg.sender] = newMinted;
        _mint(msg.sender, amount);
    }

    function ownerMint(address to, uint256 amount) external onlyOwner {
        require(to != address(0), "Zero address");
        _mint(to, amount);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }

    function mintedInTokens(address account) external view returns (uint256) {
        return mintedBy[account] / (10 ** decimals());
    }
}
