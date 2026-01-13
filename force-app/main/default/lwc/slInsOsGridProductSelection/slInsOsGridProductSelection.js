import { api } from "lwc";
import {
  commonUtils,
  omniscriptUtils,
  dataFormatter
} from "vlocity_ins/insUtility";
import insOsGridProductSelection from "vlocity_ins/insOsGridProductSelection";

export default class slInsOsGridProductSelection extends insOsGridProductSelection {
  @api productCodeUrls;
  /**
   * Retrieves product data in two stages:
   * 1. Gets all the eligible product ids.
   * 2. Fetch rating product details in chunks.
   */
  getProducts() {
    this.products = [];
    this.disableSortSelect = true;
    this.reFormulateFilterString();
    this.initAction.optionsMap.filters = this.serviceFilterString;
    omniscriptUtils
      .omniGenericInvoke(this, this.initAction)
      .then((response) => {
        const eligibleProductsResponse = JSON.parse(response);
        this.totalNumProducts = eligibleProductsResponse.totalNumProducts;
        if (this.totalNumProducts > 0) {
          const productIdBatches = this.groupProductIds(
            eligibleProductsResponse.products
          );
          const batchOperations = productIdBatches.map((productIds) => {
            const batchDataMap = this.getRatedProductsDataMap(productIds);
            return () => {
              return omniscriptUtils
                .omniGenericInvoke(this, batchDataMap)
                .then((res) => {
                  // Don't add data while cancelling product fetch
                  if (!this.isCancelProductFetch) {
                    const response = JSON.parse(res);
                    let records;
                    if (response.records) {
                      // format from getRatedProducts
                      records = response.records;
                    } else if (
                      response.result &&
                      response.result.listProducts
                    ) {
                      // format from getRatedGroupProducts
                      records = response.result.listProducts.records;
                    }
                    this.formatProducts(records);
                  }
                  return res;
                });
            };
          });
          this.isProductsLoading = true;
          this.concurrentPromiseWithLimit(
            this.concurrentBatchRequest,
            batchOperations
          )
            .then(() => {
              // All products have loaded by this point
              this.isProductsLoading = false;
              this.disableSortSelect = false;
              if (this.isCancelProductFetch) {
                this.isCancelProductFetch = false;
                this.applyServiceFilters();
              }
            })
            .catch((error) => commonUtils.showErrorToast.call(this, error))
            .finally(() => (this.isLoaded = true));
        } else {
          this.products = [];
          this.filteredProducts = [];
          this.prepareSortCombo();
          this.populateInlineFilters(true);
        }
      })
      .catch((error) => {
        commonUtils.showErrorToast.call(this, error);
        this.totalNumProducts = 0;
      })
      .finally(() => (this.isLoaded = true));
  }

  /**
   * Formats product data
   * @param {Object} products
   */
  formatProducts(products) {
    if (products && products.length) {
      this.products = this.products.concat(
        products.map((product) => {
          return dataFormatter.formatProduct(this.addProductConfig(product), {
            isProductSelection: true
          });
        })
      );
    }
    this.filteredProducts = this.products;

    // Map incoming product codes from DR
    const productCodeToUrls = {};
    if (this.productCodeUrls) {
      this.productCodeUrls.forEach((productCodeUrl) => {
        productCodeToUrls[productCodeUrl.productCode] = productCodeUrl;
      });
    }

    // Attach urls to filtered product objects
    let productCodeUrl = null;
    let modifiedProducts = [];
    this.filteredProducts.forEach((filteredProduct) => {
      if (productCodeToUrls.hasOwnProperty(filteredProduct.ProductCode)) {
        productCodeUrl = productCodeToUrls[filteredProduct.ProductCode];
        filteredProduct.coveredDrugsUrl = productCodeUrl.coveredDrugsUrl;
        filteredProduct.providerDirectoryUrl =
          productCodeUrl.providerDirectoryUrl;
        filteredProduct.evidenceOfCoverageUrl =
          productCodeUrl.evidenceOfCoverageUrl;
        filteredProduct.summaryOfBenefitsUrl =
          productCodeUrl.summaryOfBenefitsUrl;
      }
      modifiedProducts.push(filteredProduct);
    });
    this.filteredProducts = modifiedProducts;
    this.prepareSortCombo();
    this.populateInlineFilters(true);
  }
}