import InsOsGridProductRow from "vlocity_ins/insOsGridProductRow";
import tileTemplate from "./slInsOsGridProductRow_tile.html";

export default class slInsOsGridProductRow extends InsOsGridProductRow {
  get coveredDrugsUrl() {
    return this.product.coveredDrugsUrl;
  }

  get providerDirectoryUrl() {
    return this.product.providerDirectoryUrl;
  }

  get evidenceOfCoverageUrl() {
    return this.product.evidenceOfCoverageUrl;
  }

  get summaryOfBenefitsUrl() {
    return this.product.summaryOfBenefitsUrl;
  }

  get linkStyles() {
    return { color: "cyan" };
  }

  render() {
    return tileTemplate;
  }

  openCoveredDrugs() {
    window.open(this.coveredDrugsUrl, "_blank");
  }

  openSummaryOfBenefits() {
    window.open(this.summaryOfBenefitsUrl, "_blank");
  }

  openEvidenceOfCoverage() {
    window.open(this.evidenceOfCoverageUrl, "_blank");
  }
}