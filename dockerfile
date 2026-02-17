
# 1. เลือก base image
FROM node:208-alpine AS deps

# 2. ตั้ง working directory
WORKDIR /app

# 3. คัดลอก package.json และ package-lock.json
COPY package.json package-lock.json ./

# 4. ติดตั้ง dependencies
RUN npm ci

# 5. Build stage
FROM node:20-alpine AS builder
WORKDIR /app

# 6. คัดลอก dependencies จาก deps stage
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# 7. Build Next.js
RUN npm run build

# 8. Production stage
FROM node:20-alpine AS runner
WORKDIR /app

# 9. ตั้ง environment variables
ENV NODE_ENV production

# 10. สร้าง user สำหรับรันแอพ
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# 11. คัดลอกไฟล์ที่จำเป็นสำหรับ production
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

# 12. เปลี่ยน ownership
RUN chown -R nextjs:nodejs /app

# 13. สลับไปใช้ user ที่สร้าง
USER nextjs

# 14. เปิด port
EXPOSE 3000

# 15. ตั้ง command สำหรับรัน
CMD ["node", "server.js"]