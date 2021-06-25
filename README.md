# iOS Task

# Introduction
project contain a list of documents, this list populated by typing search query, which contain documents title and author name and when click in one of this documents get document details which contain title, author name, ISBN (International Standard Book Number) and corresponding cover image for each ISBN, if available, and if user click on title or author name that will present all related documents in document list screen.

# Requirements
This module requires the following API:
* Search by query (http://openlibrary.org/search.json?q=)
* Search by document title  (http://openlibrary.org/search.json?title=)
* Search by Author name  ( http://openlibrary.org/search.json?author=)
* Note: An API call will not return more than 100 results and it contain pagination (&page=)
* Cover image by document ISBNs  (http://covers.openlibrary.org/b/isbn/<isbn-value>-<size>.jpg)
* Note:  <isbn-value> is document isbn <size> is the cover size specified as S, M or L
