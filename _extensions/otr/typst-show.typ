#show: otr-proceedings.with(
$if(title)$
  title: [$title$],
$endif$
$if(by-author)$
  authors: (
$for(by-author)$
    (
      name: "$it.name.literal$",
$if(it.attributes.corresponding)$
      corresponding: true,
$endif$
$if(it.affiliations)$
      affiliations: (
$for(it.affiliations)$
        (
$if(it.number)$
          number: "$it.number$",
$endif$
          text: "$if(it.group)$$it.group$, $endif$$if(it.department)$$it.department$, $endif$$it.name$$if(it.city)$, $it.city$$endif$$if(it.region)$, $it.region$$endif$$if(it.country)$, $it.country$$endif$",
        ),
$endfor$
      ),
$endif$
$if(it.email)$
      email: "$it.email$",
$endif$
$if(it.orcid)$
      orcid: "$it.orcid$",
$endif$
$if(it.url)$
      url: "$it.url$",
$endif$
    ),
$endfor$
  ),
$endif$
$if(abstract)$
  abstract: [$abstract$],
$endif$
$if(keywords)$
  keywords: ($for(keywords)$"$it$", $endfor$),
$endif$
$if(doi)$
  doi: "$doi$",
$endif$
$if(published)$
  published: "$published$",
$endif$
  logo: "_extensions/otr/otr-proceedings-logo.png",
)
