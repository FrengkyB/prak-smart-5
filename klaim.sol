// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title InsuranceClaimTracker
 * @dev Kontrak untuk melacak status klaim asuransi secara transparan di blockchain.
 */
contract InsuranceClaimTracker {
    
    enum Status { DokumenLengkap, SedangDiproses, Disetujui, Ditolak }

    struct Claim {
        string policyNumber;
        string claimType;
        Status currentStatus;
        uint256 lastUpdate;
        bool exists;
    }

    // Mapping dari ID Klaim ke data Klaim
    mapping(string => Claim) private claims;
    
    // Alamat admin (perusahaan asuransi) yang boleh mengubah status
    address public admin;

    event StatusUpdated(string claimId, Status newStatus, uint256 timestamp);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Hanya admin asuransi yang dapat mengubah status");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    /**
     * @dev Mendaftarkan klaim baru ke dalam sistem
     */
    function registerClaim(string memory _claimId, string memory _policyNumber, string memory _claimType) public onlyAdmin {
        require(!claims[_claimId].exists, "ID Klaim sudah terdaftar");

        claims[_claimId] = Claim({
            policyNumber: _policyNumber,
            claimType: _claimType,
            currentStatus: Status.DokumenLengkap,
            lastUpdate: block.timestamp,
            exists: true
        });

        emit StatusUpdated(_claimId, Status.DokumenLengkap, block.timestamp);
    }

    /**
     * @dev Memperbarui status klaim
     */
    function updateStatus(string memory _claimId, Status _newStatus) public onlyAdmin {
        require(claims[_claimId].exists, "Klaim tidak ditemukan");
        
        claims[_claimId].currentStatus = _newStatus;
        claims[_claimId].lastUpdate = block.timestamp;

        emit StatusUpdated(_claimId, _newStatus, block.timestamp);
    }

    /**
     * @dev Nasabah dapat mengecek status klaim mereka
     */
    function getClaimStatus(string memory _claimId) public view returns (
        string memory policyNumber,
        string memory claimType,
        string memory status,
        uint256 lastUpdate
    ) {
        require(claims[_claimId].exists, "Klaim tidak ditemukan");
        
        Claim storage c = claims[_claimId];
        
        if (c.currentStatus == Status.DokumenLengkap) status = "Dokumen Lengkap";
        else if (c.currentStatus == Status.SedangDiproses) status = "Sedang Diproses";
        else if (c.currentStatus == Status.Disetujui) status = "Disetujui";
        else status = "Ditolak";

        return (c.policyNumber, c.claimType, status, c.lastUpdate);
    }
}