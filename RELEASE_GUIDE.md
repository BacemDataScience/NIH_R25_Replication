# GitHub and Zenodo release guide

## 1. Build and check locally

Download the supplied NIH_R25_Replication_v1.0.0.zip and Create_NIH_R25_Release.R to the same folder. Open the script in RStudio and click Source. The default repeats the R analysis and compares the numerical outputs. The new timestamped folder contains GitHub/NIH_R25_Replication, Verification, RELEASE_CHECK.txt, and NIH_R25_ZENODO_v1.0.0.zip. Use the folder printed in the console. No API tokens, GitHub or Zenodo login are used by the script. The native R ZIP function is called with its explicit utils namespace. On Windows, the optional R zip package may be installed if needed.

Alternatively, extract the supplied ZIP. Run Run_All.R or Create_NIH_R25_Release.R directly from the extracted root.

Confirm contributor order, affiliations if adding them, author permission to disseminate, journal review anonymity and source redistribution rights. The proposed MIT code license and CC BY 4.0 license for author-generated outputs should be approved before public release. Do not put private reviewer materials or the Word manuscript into the public repository.

## 2. GitHub

Suggested repository name: NIH-R25-Replication. Create an empty repository on GitHub. Keep it private until the authors approve public access. Upload or commit the files INSIDE GitHub/NIH_R25_Replication, including .zenodo.json, .gitattributes, .gitignore and CITATION.cff. Do not commit the Verification folder, outer ZIP, or .git history. In GitHub Desktop use Add Local Repository/Create a repository and publish the selected local folder.

Optional Git commands, run in the extracted repository root after one-time Git identity configuration:
```sh
git init
git add .
git commit -m "NIH R25 replication v1.0.0"
git branch -M main
git remote add origin https://github.com/YOUR-ACCOUNT/NIH-R25-Replication.git
git push -u origin main
```
Replace YOUR-ACCOUNT with your actual account. Review the staged files with git status before committing. The .gitattributes file preserves archival byte hashes on Windows.

## 3. Zenodo -- choose ONE route

### Recommended: GitHub release integrated with Zenodo

1. Sign in to https://zenodo.org/ and connect your GitHub account. In the Zenodo profile menu open GitHub and sync/enable the selected repository.
2. After author approval for public dissemination, set the repository public and verify Zenodo has access. Create a GitHub release with tag v1.0.0 and title "NIH R25 replication v1.0.0". Check that the source tree contains all files.
3. Zenodo archives the tagged release and registers a DOI. The .zenodo.json file pre-fills the archive metadata. Review it after processing and confirm it mirrors the author list and license decisions.
4. Use the **version-specific DOI** as the reproducibility reference in the article. Add the actual repository URL and DOI to GitHub README/CITATION (if editing the archived contents, create a subsequent version; do not modify the already archived version).

Official instructions: https://help.zenodo.org/docs/vcs/enable-repository/ and https://help.zenodo.org/docs/vcs/archive-software/vcs-upload/

### Alternative: direct Zenodo data/software deposit

1. In Zenodo, choose New upload. Upload NIH_R25_ZENODO_v1.0.0.zip (the supplied candidate ZIP is equivalent in contents if verified).
2. Choose Dataset if emphasizing the research data or Software if archiving the analysis software. Use the title, author order and description in .zenodo.json. Specify version 1.0.0, appropriate license and keywords. Add the actual GitHub repository URL as a related identifier if available.
3. Reserve a DOI from the DOI field in a draft, if needed. Review the files and metadata. Publish only when the authors are ready and the journal review process permits.
4. Check the resulting version DOI and download. A draft reserved DOI is not yet a published, accessible record.

Official instructions: https://help.zenodo.org/docs/deposit/create-new-upload/ and https://help.zenodo.org/docs/deposit/describe-records/reserve-doi/

Avoid duplicate archival records for the same release. If using GitHub integration, do not separately publish the same candidate ZIP as another Zenodo deposit. A manual deposit is an alternative archival route.

## 4. Finalize the manuscript

For confidential review, attach an anonymized supplement if the journal requests it. Named GitHub and Zenodo releases identify contributors. Replace placeholders in the availability statement only after confirming real repository URLs and a resolvable DOI. Keep the frozen December 16, 2026 snapshot and version tag in the data citation.
