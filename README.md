# HOW TO TAX?: เข้าใจภาษีแบบ "เห็นภาพ"

## สรุปสำหรับทีม (อัปเดต 4 ธ.ค. 2026)

- **คืออะไร:** เว็บอธิบายขั้นบันไดภาษีเงินได้บุคคลธรรมดาแบบเห็นภาพ (สไลเดอร์/กราฟ D3) เป็นโปรเจกต์เว็บยุคแรกก่อนทำแอป Thai Tax Easy
- **สถานะ:** **ยังไม่ยืนยันว่า deploy อยู่ที่ใดในตอนนี้** · โค้ดหยุดพัฒนา ธ.ค. 2025 · repo ยัง public เพื่ออ้างอิง
- **เทคโนโลยี:** React (Create React App) · D3 · ไฟล์ static ที่ build แล้ว
- **รันในเครื่อง (ลองจริงแล้ว ผ่าน):**
  ```bash
  npm ci
  npm start        # เปิด http://localhost:3000
  npm run build    # build ผ่าน
  npm test
  ```
- **ไฟล์ลับที่ต้องมีแต่ไม่อยู่ใน git:** ไม่พบ — โปรเจกต์นี้ไม่มีไฟล์ env/คีย์
- **โครงสร้างหลัก:** `src/{components,data,hooks}` · `public/` · ไฟล์ภาพ/psd ของงานออกแบบที่ root

---

## เอกสารเดิม (ต้นฉบับ)

This project was bootstrapped with [Create React App](https://github.com/facebook/create-react-app).

## Available Scripts

In the project directory, you can run:

### `yarn start`

Runs the app in the development mode.\
Open [http://localhost:3000](http://localhost:3000) to view it in the browser.

The page will reload if you make edits.\
You will also see any lint errors in the console.

### `yarn test`

Launches the test runner in the interactive watch mode.\
See the section about [running tests](https://facebook.github.io/create-react-app/docs/running-tests) for more information.

### `yarn build`

Builds the app for production to the `build` folder.\
It correctly bundles React in production mode and optimizes the build for the best performance.

The build is minified and the filenames include the hashes.\
Your app is ready to be deployed!

See the section about [deployment](https://facebook.github.io/create-react-app/docs/deployment) for more information.

### `yarn eject`

**Note: this is a one-way operation. Once you `eject`, you can’t go back!**

If you aren’t satisfied with the build tool and configuration choices, you can `eject` at any time. This command will remove the single build dependency from your project.

Instead, it will copy all the configuration files and the transitive dependencies (webpack, Babel, ESLint, etc) right into your project so you have full control over them. All of the commands except `eject` will still work, but they will point to the copied scripts so you can tweak them. At this point you’re on your own.

You don’t have to ever use `eject`. The curated feature set is suitable for small and middle deployments, and you shouldn’t feel obligated to use this feature. However we understand that this tool wouldn’t be useful if you couldn’t customize it when you are ready for it.

## Learn More

You can learn more in the [Create React App documentation](https://facebook.github.io/create-react-app/docs/getting-started).

To learn React, check out the [React documentation](https://reactjs.org/).

### Code Splitting

This section has moved here: [https://facebook.github.io/create-react-app/docs/code-splitting](https://facebook.github.io/create-react-app/docs/code-splitting)

### Analyzing the Bundle Size

This section has moved here: [https://facebook.github.io/create-react-app/docs/analyzing-the-bundle-size](https://facebook.github.io/create-react-app/docs/analyzing-the-bundle-size)

### Making a Progressive Web App

This section has moved here: [https://facebook.github.io/create-react-app/docs/making-a-progressive-web-app](https://facebook.github.io/create-react-app/docs/making-a-progressive-web-app)

### Advanced Configuration

This section has moved here: [https://facebook.github.io/create-react-app/docs/advanced-configuration](https://facebook.github.io/create-react-app/docs/advanced-configuration)

### Deployment

This section has moved here: [https://facebook.github.io/create-react-app/docs/deployment](https://facebook.github.io/create-react-app/docs/deployment)

### `yarn build` fails to minify

This section has moved here: [https://facebook.github.io/create-react-app/docs/troubleshooting#npm-run-build-fails-to-minify](https://facebook.github.io/create-react-app/docs/troubleshooting#npm-run-build-fails-to-minify)
