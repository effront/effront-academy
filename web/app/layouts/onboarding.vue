<script setup lang="ts">
</script>

<template>
  <div class="min-h-screen flex flex-col items-center">
    <div class="flex justify-center pt-8 pb-6">
      <NuxtLink
        to="/"
        class="flex items-center gap-2.5 opacity-60 hover:opacity-100 transition-opacity"
      >
        <img
          src="/logos/effront-mark.png"
          alt="Effront"
          class="h-7 w-7 object-contain"
        >
        <span
          class="font-bold text-base tracking-tight text-white"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Academy
        </span>
      </NuxtLink>
    </div>

    <div class="flex-1 w-full max-w-lg px-4 pb-12">
      <slot />
    </div>
  </div>
</template>
