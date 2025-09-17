export const POOL_ABI = [
    "function slot0() view returns (uint160,int24,uint16,uint16,uint16,uint8,bool)",
    "function tickSpacing() view returns (int24)"
  ];
  
  export const ALM_ABI = [
    "function positionId() view returns (uint256)",
    "function rebalance() returns (uint256)",
    "function info() view returns (address,address,uint24,uint256)"
  ];
  