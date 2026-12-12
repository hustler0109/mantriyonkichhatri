-- STEP 6: dashboard clean-up + gallery folders + temple cards. Run ONCE in Supabase > SQL Editor. Safe to run twice.

-- 1. Remove the Newspaper Features folder and everything belonging to the deleted Restoration and Videos pages
delete from public.folders where module='gallery' and name_en='Newspaper Features';
delete from public.folders where module='restoration';
delete from public.items where module in ('restoration','videos');
delete from public.folders where module='videos';
delete from public.page_content where page in ('restoration','videos');

-- 2. Gallery folders: Shivratri 2026, Before Restoration, After Restoration (Bhagwat Katha stays first)
update public.folders set sort=10 where module='gallery' and name_en='Bhagwat Katha';
insert into public.folders (id,module,name_en,name_hi,desc_en,desc_hi,cover_path,sort,published) values
  ('09dbda53-8887-56fa-95bb-2069fcfc0da1','gallery','Shivratri 2026','महाशिवरात्रि 2026','Shivratri celebrations at the Chhatri.','छतरी में महाशिवरात्रि का उत्सव।','assets/shivratri/shivratri-03.jpeg',20,true),
  ('34b9a8ff-f43f-5231-b3a3-4801af0e1dca','gallery','Before Restoration','जीर्णोद्धार से पहले','The chhatri as it stood before restoration.','जीर्णोद्धार से पहले छतरी की स्थिति।','assets/prior-restoration/100.JPG',30,true),
  ('e6c66511-f866-51a7-a867-a6d2b06ff722','gallery','After Restoration','जीर्णोद्धार के बाद','The renewed chhatri after restoration.','जीर्णोद्धार के बाद छतरी का नवीन स्वरूप।','assets/after-restoration/tour-14.jpg',40,true)
on conflict (id) do nothing;

insert into public.items (id,module,folder_id,title_en,title_hi,media_path,sort,published) values
  ('4270561a-81e9-5873-8c5b-a02126c67b73','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · photograph 01','महाशिवरात्रि 2026 · चित्र 01','assets/shivratri/shivratri-01.jpeg',10,true),
  ('0cc54381-a1cb-5290-83d3-27a5792ae8dc','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · photograph 02','महाशिवरात्रि 2026 · चित्र 02','assets/shivratri/shivratri-02.jpeg',20,true),
  ('e5d33562-46ea-5910-94e9-103e6cd3215d','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · photograph 03','महाशिवरात्रि 2026 · चित्र 03','assets/shivratri/shivratri-03.jpeg',30,true),
  ('c1692d78-e2c3-5cb4-8fc5-cdaf9de62b3d','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · photograph 04','महाशिवरात्रि 2026 · चित्र 04','assets/shivratri/shivratri-04.jpeg',40,true),
  ('cf7b72ef-c72b-550f-8aef-6e709cc19b3f','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · photograph 05','महाशिवरात्रि 2026 · चित्र 05','assets/shivratri/shivratri-05.jpeg',50,true),
  ('7081eeb6-222a-5d68-91cd-42118d173e53','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · photograph 06','महाशिवरात्रि 2026 · चित्र 06','assets/shivratri/shivratri-06.jpeg',60,true),
  ('fc288950-9d2f-5890-8309-1da874b7bfa6','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · video 01','महाशिवरात्रि 2026 · वीडियो 01','assets/shivratri/shivratri-video-01.mp4',70,true),
  ('20b74701-9a33-59dd-9079-dad1e69c7764','gallery','09dbda53-8887-56fa-95bb-2069fcfc0da1','Shivratri 2026 · video 02','महाशिवरात्रि 2026 · वीडियो 02','assets/shivratri/shivratri-video-02.mp4',80,true),
  ('69e7d624-2b0c-51a1-a1fd-c788cb0a24d0','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 100','जीर्णोद्धार से पहले · 100','assets/prior-restoration/100.JPG',10,true),
  ('43cf6605-4185-52ef-b350-fc39198d5ae9','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 107','जीर्णोद्धार से पहले · 107','assets/prior-restoration/107.JPG',20,true),
  ('6b2f9b1d-430d-53c1-8118-b0837145b05b','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 108','जीर्णोद्धार से पहले · 108','assets/prior-restoration/108.JPG',30,true),
  ('dd39d8ba-d8cc-56fb-b8b5-7ae79ff5dd6d','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 109','जीर्णोद्धार से पहले · 109','assets/prior-restoration/109.JPG',40,true),
  ('877cc881-ff19-59bf-baab-cbe7c5b6d4b8','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 110','जीर्णोद्धार से पहले · 110','assets/prior-restoration/110.JPG',50,true),
  ('e5ce36e1-92a0-504e-bdbc-b40700b425c0','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 112','जीर्णोद्धार से पहले · 112','assets/prior-restoration/112.JPG',60,true),
  ('9f77bffe-ef7f-5e45-be97-0d076a138238','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 113','जीर्णोद्धार से पहले · 113','assets/prior-restoration/113.JPG',70,true),
  ('299aebea-d485-5d3f-b883-1e2770275fa8','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 115','जीर्णोद्धार से पहले · 115','assets/prior-restoration/115.JPG',80,true),
  ('680888cf-ac89-5e53-ad98-de7aca5bb589','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 117','जीर्णोद्धार से पहले · 117','assets/prior-restoration/117.JPG',90,true),
  ('a4d57a95-6aee-5237-b462-e968d94b7f24','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 118','जीर्णोद्धार से पहले · 118','assets/prior-restoration/118.JPG',100,true),
  ('43dcebb1-c6e7-5831-9832-1e6d3137f015','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 13','जीर्णोद्धार से पहले · 13','assets/prior-restoration/13.JPG',110,true),
  ('ca8931f6-8314-5313-b8e4-ee6f1a60f190','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 17','जीर्णोद्धार से पहले · 17','assets/prior-restoration/17.JPG',120,true),
  ('c8c22233-6ed4-5397-9dd0-16066d27cb6c','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 19','जीर्णोद्धार से पहले · 19','assets/prior-restoration/19.JPG',130,true),
  ('0f45acb3-30d6-515c-afcd-76c2f8aade1f','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 20','जीर्णोद्धार से पहले · 20','assets/prior-restoration/20.JPG',140,true),
  ('ff797079-b07f-5b87-b75a-e02e332440e4','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 20181022_070114','जीर्णोद्धार से पहले · 20181022_070114','assets/prior-restoration/20181022_070114.jpg',150,true),
  ('92c73820-af92-53ad-8cc4-78608fbbc27c','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · 21','जीर्णोद्धार से पहले · 21','assets/prior-restoration/21.JPG',160,true),
  ('205d5a69-68cc-5325-9b99-492072d8a6d1','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · DSCN1841','जीर्णोद्धार से पहले · DSCN1841','assets/prior-restoration/DSCN1841.JPG',170,true),
  ('606d3edb-073e-50d2-bf92-1b2618b3a314','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · DSCN1842','जीर्णोद्धार से पहले · DSCN1842','assets/prior-restoration/DSCN1842.JPG',180,true),
  ('fe128829-1428-5f33-baf0-0a65bb31489e','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · DSCN1843','जीर्णोद्धार से पहले · DSCN1843','assets/prior-restoration/DSCN1843.JPG',190,true),
  ('c0d89c6e-22d0-58cb-ae94-730a5dbca509','gallery','34b9a8ff-f43f-5231-b3a3-4801af0e1dca','Before restoration · DSCN1844','जीर्णोद्धार से पहले · DSCN1844','assets/prior-restoration/DSCN1844.JPG',200,true),
  ('f8ab26ba-c58c-539b-a9fc-42cbc4d3ba80','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 01','जीर्णोद्धार के बाद · 01','assets/after-restoration/tour-01.jpg',10,true),
  ('7ee65327-85eb-5a28-bef0-232d290f42db','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 04','जीर्णोद्धार के बाद · 04','assets/after-restoration/tour-04.jpg',20,true),
  ('c026d974-91a1-55cb-ac62-a4763dea12b3','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 05','जीर्णोद्धार के बाद · 05','assets/after-restoration/tour-05.jpg',30,true),
  ('c0701240-f5a7-50ea-8356-c43660985c97','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 06','जीर्णोद्धार के बाद · 06','assets/after-restoration/tour-06.jpg',40,true),
  ('7b8be674-f891-50f0-8e0f-1d5c6849a79e','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 07','जीर्णोद्धार के बाद · 07','assets/after-restoration/tour-07.jpg',50,true),
  ('49b8b1ed-0c63-5725-a71f-fa684db77f77','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 08','जीर्णोद्धार के बाद · 08','assets/after-restoration/tour-08.jpg',60,true),
  ('6e9c9459-93cc-54e4-bf5c-1aaee1293121','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 09','जीर्णोद्धार के बाद · 09','assets/after-restoration/tour-09.jpg',70,true),
  ('23e3bdbc-762d-536b-93a6-fd15be16f552','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 10','जीर्णोद्धार के बाद · 10','assets/after-restoration/tour-10.jpg',80,true),
  ('c086e96c-e8f4-5c31-95c4-2f3c57724aee','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 12','जीर्णोद्धार के बाद · 12','assets/after-restoration/tour-12.jpg',90,true),
  ('ff666e87-30fa-5984-9315-d0c1d9f97044','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 13','जीर्णोद्धार के बाद · 13','assets/after-restoration/tour-13.jpg',100,true),
  ('ff12411b-6aea-5c56-9e4f-381182cf4690','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 14','जीर्णोद्धार के बाद · 14','assets/after-restoration/tour-14.jpg',110,true),
  ('082ebd79-ecb6-5a16-8939-4e2d02924201','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 15','जीर्णोद्धार के बाद · 15','assets/after-restoration/tour-15.jpg',120,true),
  ('abf00bb8-cda4-5cfa-a70a-bf7e20c05949','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 16','जीर्णोद्धार के बाद · 16','assets/after-restoration/tour-16.jpg',130,true),
  ('277e232b-2984-5278-ad30-32f08613b54a','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 17','जीर्णोद्धार के बाद · 17','assets/after-restoration/tour-17.jpg',140,true),
  ('4bb7295d-36f0-569a-9718-41d98907997f','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 18','जीर्णोद्धार के बाद · 18','assets/after-restoration/tour-18.jpg',150,true),
  ('57e4a7c8-ff98-5cf4-b80a-f4e932db1d8f','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 19','जीर्णोद्धार के बाद · 19','assets/after-restoration/tour-19.jpg',160,true),
  ('ece6ec55-0034-5cd0-a8cd-78d2f83b1a2f','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 20','जीर्णोद्धार के बाद · 20','assets/after-restoration/tour-20.jpg',170,true),
  ('d8ba669e-7892-57ec-8b09-dcf8b364d097','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 21','जीर्णोद्धार के बाद · 21','assets/after-restoration/tour-21.jpg',180,true),
  ('1658e926-d8bf-5f3f-8474-73b0c3dd6764','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 23','जीर्णोद्धार के बाद · 23','assets/after-restoration/tour-23.jpg',190,true),
  ('86bf7681-759f-5376-9c73-74436dd80112','gallery','e6c66511-f866-51a7-a867-a6d2b06ff722','After restoration · 24','जीर्णोद्धार के बाद · 24','assets/after-restoration/tour-24.jpg',200,true)
on conflict (id) do nothing;

-- 3. Temple cards (so they can be added / removed / re-ordered from the dashboard)
insert into public.items (id,module,title_en,title_hi,body_en,body_hi,label_en,media_path,sort,published) values
  ('9c7e44a3-3b60-57e0-a04e-f99524370e07','temples','Shiva Temple','शिव मंदिर','A place of worship devoted to Lord Shiva.','भगवान शिव की उपासना का पावन स्थल।','','assets/shiva.jpeg',10,true),
  ('f826d6db-ae4a-5ef7-bdfa-7496d2a2fa68','temples','Hanuman Ji Temple','हनुमान जी मंदिर','A sacred space dedicated to Lord Hanuman.','भगवान हनुमान को समर्पित पवित्र स्थल।','','assets/hanumanji.jpeg',20,true),
  ('d36ae625-3c4d-5a0e-b13a-f8d449500f00','temples','Gaurishankar Temple','गौरीशंकर मंदिर','A sacred shrine of Lord Shiva and Goddess Parvati beneath the Chhatri.','छतरी के नीचे भगवान शिव और माता पार्वती का पावन मंदिर।','','assets/gaurishankar.jpeg',30,true),
  ('1b1c9260-2457-556b-a8e4-cb9460cbdb6d','temples','Durga Mata Temple','दुर्गा माता मंदिर','A place of devotion to Maa Durga.','माँ दुर्गा की आराधना का पावन स्थल।','58% center','assets/durgama.jpeg',40,true)
on conflict (id) do nothing;
