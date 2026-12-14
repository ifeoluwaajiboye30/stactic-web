## manual process

- coloned the repo to my desktop
- create an s3 bucket that allows public access on aws 
- drag or upload your folders and file to the s3bucket 
- go to properties and enable stactic website hosting 
- then to permissions to configure the get object bucket policy
- save changes 
- and then copy the bucket end point and visit the web

## terraform and gitaction process 

- create a bucket using terraform with the bucket policy, public access block, website configuration and output the website endpoint or you can pick that up from aws itself 
