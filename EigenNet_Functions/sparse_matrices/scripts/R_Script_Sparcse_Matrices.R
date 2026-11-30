################################################################################
##                    Understanding Sparse Matrices                            
## 
## This R script is part of the EigenNET project's Dense_NN and OrthoFlow
## components and is included in the project's collection of methods and
## dealing with sparsely populated matrices can play a significant role. 
##
##
## GitHub: https://github.com/SuprenumDE/EigenNET/tree/main/EigenNet_Functions
## 
## In this repository, you'll find even more examples, such as Matlab code
##
## Guenter Faes, eigennet@faes.de
## Version 0.1.00, 20.11.2026
## R-Version: 4.6.1  
## OS Windows 11
##
################################################################################


###############################################################
# 1. Structure of a Classical Laplace Matrix
#
#    Each element of matrix A is connected only to its immediate 
#    neighbor.
#    
#    In graph theory, the Laplace matrix is a matrix that describes the
#    relationships between the vertices and edges of a graph. Among other things,
#    it is used to calculate the number of spanning trees and to estimate the
#    expansivity of regular graphs. It is a discrete version of the Laplace operator.
#    Laplace matrices—and in particular their eigenvectors corresponding to small
#    eigenvalues—are used in spectral clustering, a method of cluster analysis.
#    (Wikipedia, 20.11.2026)
###############################################################

n <- 8

A <- matrix(0, n, n)

for(i in 1:n)
{
  # Main Diagonal:
  A[i,i] <- 2
  
  # Subdiagonal:
  if(i > 1)
    A[i,i-1] <- -1
  
  # Top diagonal:
  if(i < n)
    A[i,i+1] <- -1
}

print(A)

###############################################################
# 2. Analyze the matrix
#    Determine the occupancy rate (element #0)
###############################################################

nnz <- sum(A != 0)
total <- length(A)

fillratio <- 100 * nnz / total

cat("Description  of Matrix A:\n",
    "Total entries   :", total, "\n", 
    "Non-zero entries:", nnz, "\n",
    sprintf("Occupancy rate : %.2f %%\n\n", fillratio))

###############################################################
# 3. How big is the effect, really?
#    To illustrate the potential memory savings achieved by
#    excluding the zero elements, a significantly larger matrix
#    is simulated.
###############################################################

n.large <- 1000

A_large <- matrix(0, n.large, n.large)

for(i in 1:n.large)
{
  # Main Diagonal:
  A_large[i,i] <- 2
  
  # Subdiagonal:
  if(i > 1)
    A_large[i,i-1] <- -1
  
  # Top diagonal:
  if(i < n.large)
    A_large[i,i+1] <- -1
}


nnz_large <- sum(A_large != 0)
total_large <- length(A_large)

fillratio_large <- 100 * nnz_large / total_large

cat("Description  of Matrix A_large:\n",
    "Total entries   :", total_large, "\n", 
    "Non-zero entries:", nnz_large, "\n",
    sprintf("Occupancy rate : %.2f %%\n\n", fillratio_large))



###############################################################
# 4. Only the non-zero elements are of interest
#    The positions of the non-zero entries in the matrix are
#    identified.
###############################################################

# Which elements are #0?
idx <- which(A != 0, arr.ind = TRUE)

triplets <- data.frame(
  row = idx[,2],
  col = idx[,1],
  value = A[idx]
)

# Be careful with large matrices; you might want to use `head()` here.
print(triplets) 


###############################################################
# 5. Sparse Matrices Using the Matrix Package
###############################################################

library(Matrix)

A_S <- bandSparse(
  n,
  k = c(-1,0,1),
  diagonals = list(
    rep(-1,n-1),
    rep( 2,n),
    rep(-1,n-1)
  )
);

print(A_S)


###############################################################
# 6. A Look Under the Hood of the bandSparse Function
###############################################################


# Structure of matrix A_S:
str(A_S)

cat("\nCompressed Sparse Column (CSC)-Format:\n",
    "Non-zero entries (x):", A_S@x, "\n",
    "Row indices (i):", A_S@i, "\n",
    "Column pointer (p):", A_S@p, "\n\n")



###############################################################
# 7. A simple reconstruction of matrix A from A_S
#    Keep in mind that the indexes are required for
#    reconstruction and must be stored as triplets, just as
#    they are in the data frame. In this example, they are
#    stored in the object A_S.
###############################################################


A_recon <- as.matrix(A_S); A_recon

  
### End of Script

